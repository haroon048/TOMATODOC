import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../navigation/screens/main_navigation_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_logo_header.dart';
import '../widgets/loading_dialog.dart';
import 'email_verification_screen.dart';
import 'register_screen.dart';

/// Login (Nov 17, 2026): gradient brand header on top, the form in a
/// rounded card below it, guest + create-account below the card.
class LoginScreen extends StatefulWidget {
  final bool isEntry;

  const LoginScreen({super.key, this.isEntry = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGuestLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
    );
  }

  void _finish(bool loggedIn) {
    if (widget.isEntry) {
      _goHome();
    } else {
      Navigator.of(context).pop(loggedIn);
    }
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    final loc = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    LoadingDialog.show(context, loc.translate('signing_in'));

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (mounted) LoadingDialog.hide(context);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      if (auth.isEmailVerified) {
        _finish(true);
      } else {
        final verified = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => EmailVerificationScreen(
              email: _emailController.text.trim(),
              isEntry: widget.isEntry,
            ),
          ),
        );
        if (!mounted) return;
        if (verified == true) {
          if (!widget.isEntry) _finish(true);
        } else {
          await auth.logout();
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? loc.translate('error_general')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleGuest() async {
    if (_isGuestLoading) return;
    setState(() => _isGuestLoading = true);
    await context.read<AuthProvider>().continueAsGuest();
    if (!mounted) return;
    setState(() => _isGuestLoading = false);
    _finish(false);
  }

  Future<void> _handleForgotPassword(BuildContext context) async {
    final email = _emailController.text.trim();
    final loc = AppLocalizations.of(context);
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.translate('forgot_password_enter_email')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.forgotPassword(email);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? loc.translate('reset_email_sent')
              : (auth.errorMessage ?? loc.translate('error_general')),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthLogoHeader(
                title: loc.translate('login_title'),
                subtitle: loc.translate('login_subtitle'),
                onBack: widget.isEntry
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: AppCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: _emailController,
                              label: loc.translate('email_label'),
                              hint: loc.translate('email_hint'),
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return loc.translate('err_email_required');
                                }
                                if (!value.contains('@') ||
                                    !value.contains('.')) {
                                  return loc.translate('err_email_invalid');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              controller: _passwordController,
                              label: loc.translate('password_label'),
                              hint: loc.translate('password_hint'),
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () {
                                  setState(() =>
                                      _obscurePassword = !_obscurePassword);
                                },
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return loc.translate('err_password_required');
                                }
                                if (value.length < 6) {
                                  return loc.translate('err_password_min');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    _handleForgotPassword(context),
                                child: Text(
                                  loc.translate('forgot_password'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            AppButton(
                              text: loc.translate('btn_login'),
                              isLoading: _isLoading,
                              onPressed: _handleLogin,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                const Expanded(child: Divider()),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Text(
                                    loc.translate('login_divider_or'),
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Expanded(child: Divider()),
                              ],
                            ),
                            const SizedBox(height: 20),
                            AppButton(
                              text: loc.translate('btn_continue_guest'),
                              isOutlined: true,
                              icon: Icons.person_outline_rounded,
                              isLoading: _isGuestLoading,
                              onPressed: _handleGuest,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            loc.translate('no_account_prompt'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.textSecondary),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) =>
                                    RegisterScreen(isEntry: widget.isEntry),
                              ),
                            );
                          },
                          child: Text(
                            loc.translate('btn_register'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
