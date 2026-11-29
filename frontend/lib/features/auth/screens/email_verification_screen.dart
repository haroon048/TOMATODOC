import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../navigation/screens/main_navigation_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_logo_header.dart';
import 'login_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  final bool isEntry;

  const EmailVerificationScreen({
    super.key,
    required this.email,
    this.isEntry = false,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen>
    with WidgetsBindingObserver {
  bool _isChecking = false;
  bool _isResending = false;
  bool _notVerified = false;
  bool _linkSent = false;
  bool _entered = false;
  int _cooldown = 60;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCooldownTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _autoCheckOnResume();
    }
  }

  Future<void> _autoCheckOnResume() async {
    if (_isChecking || _entered) return;
    final auth = context.read<AuthProvider>();
    final verified = await auth.checkEmailVerified();
    if (!mounted || _entered) return;
    if (verified) {
      _enterApp();
    }
  }

  void _enterApp() {
    if (_entered || !mounted) return;
    _entered = true;
    if (widget.isEntry) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else {
      Navigator.of(context).pop(true);
    }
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

  Future<void> _handleCheckVerified() async {
    if (_isChecking) return;
    setState(() {
      _isChecking = true;
      _notVerified = false;
    });
    final auth = context.read<AuthProvider>();
    final verified = await auth.checkEmailVerified();
    if (!mounted) return;
    setState(() => _isChecking = false);
    if (verified) {
      _enterApp();
    } else {
      setState(() => _notVerified = true);
    }
  }

  Future<void> _handleResend() async {
    if (_cooldown > 0 || _isResending) return;
    final loc = AppLocalizations.of(context);
    setState(() {
      _isResending = true;
      _linkSent = false;
    });
    final auth = context.read<AuthProvider>();
    final sent = await auth.sendVerificationEmail();
    if (!mounted) return;
    setState(() {
      _isResending = false;
      if (sent) {
        _linkSent = true;
        _cooldown = 60;
      }
    });
    if (sent) {
      _startCooldownTimer();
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

  Future<void> _exitUnverified() async {
    if (!mounted) return;
    if (widget.isEntry) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen(isEntry: true)),
      );
    } else {
      Navigator.of(context).pop(false);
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
                title: loc.translate('verify_email_title'),
                subtitle: loc
                    .translate('verify_email_subtitle')
                    .replaceAll('{email}', widget.email),
                onBack: _exitUnverified,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.mark_email_read_outlined,
                        size: 64,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        loc.translate('verify_email_note'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_notVerified)
                        Text(
                          loc.translate('verify_email_not_yet'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (_notVerified) const SizedBox(height: 8),
                      if (_linkSent)
                        Text(
                          loc.translate('verify_email_sent'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (_linkSent) const SizedBox(height: 8),
                      const SizedBox(height: 8),
                      AppButton(
                        text: loc.translate('verify_email_check_button'),
                        isLoading: _isChecking,
                        onPressed: _handleCheckVerified,
                      ),
                      const SizedBox(height: 16),
                      if (_cooldown > 0)
                        Text(
                          loc
                              .translate('verify_email_resend_in')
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
                            loc.translate('verify_email_resend'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      TextButton(
                        onPressed: _exitUnverified,
                        child: Text(
                          loc.translate('verify_email_change'),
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
