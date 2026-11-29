import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../services/otp_service.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_logo_header.dart';
import '../widgets/loading_dialog.dart';
import '../widgets/otp_code_field.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String fullName;
  final String email;
  final String password;
  final bool isEntry;

  const OtpVerificationScreen({
    super.key,
    required this.fullName,
    required this.email,
    required this.password,
    this.isEntry = false,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _codeFieldKey = GlobalKey<OtpCodeFieldState>();
  String _code = '';
  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorKey;
  int _cooldown = 60;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _startCooldownTimer();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _handleVerify() async {
    if (_code.length != 6 || _isVerifying) return;
    final loc = AppLocalizations.of(context);
    setState(() {
      _isVerifying = true;
      _errorKey = null;
    });
    final auth = context.read<AuthProvider>();
    final verified = await auth.verifyEmailCode(widget.email, _code);
    if (!mounted) return;
    if (!verified) {
      setState(() {
        _isVerifying = false;
        _errorKey = otpErrorLocalizationKey(auth.otpErrorCode);
      });
      return;
    }
    LoadingDialog.show(context, loc.translate('creating_account'));
    final created = await auth.register(
      widget.fullName,
      widget.email,
      widget.password,
    );
    if (mounted) LoadingDialog.hide(context);
    if (!mounted) return;
    setState(() => _isVerifying = false);
    if (created) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? loc.translate('error_general'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleResend() async {
    if (_cooldown > 0 || _isResending) return;
    setState(() {
      _isResending = true;
      _errorKey = null;
    });
    final auth = context.read<AuthProvider>();
    final sent = await auth.sendVerificationCode(widget.email);
    if (!mounted) return;
    setState(() => _isResending = false);
    if (sent) {
      _codeFieldKey.currentState?.clear();
      setState(() {
        _code = '';
        _cooldown = 60;
      });
      _startCooldownTimer();
    } else {
      setState(
        () => _errorKey = otpErrorLocalizationKey(auth.otpErrorCode),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthLogoHeader(
                title: loc.translate('otp_title'),
                subtitle: loc
                    .translate('otp_subtitle')
                    .replaceAll('{email}', widget.email),
                onBack: () => Navigator.of(context).pop(false),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OtpCodeField(
                        key: _codeFieldKey,
                        enabled: !_isVerifying,
                        onChanged: (code) {
                          setState(() => _code = code);
                        },
                      ),
                      const SizedBox(height: 16),
                      if (_errorKey != null)
                        Text(
                          loc.translate(_errorKey!),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (_errorKey != null) const SizedBox(height: 8),
                      Text(
                        loc.translate('otp_expires_note'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        text: loc.translate('otp_verify_button'),
                        isLoading: _isVerifying,
                        onPressed:
                            _code.length == 6 ? _handleVerify : null,
                      ),
                      const SizedBox(height: 16),
                      if (_cooldown > 0)
                        Text(
                          loc
                              .translate('otp_resend_in')
                              .replaceAll('{seconds}', '$_cooldown'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        )
                      else if (_isResending)
                        const Center(
                          child: SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        )
                      else
                        TextButton(
                          onPressed: _handleResend,
                          child: Text(
                            loc.translate('otp_resend'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(
                          loc.translate('otp_change_email'),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
