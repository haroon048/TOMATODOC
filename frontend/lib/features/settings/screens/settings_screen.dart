import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_provider.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/backend_config.dart';
import '../../../core/network/direct_http_client.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../widgets/backend_status_row.dart';
import '../widgets/backend_url_dialog.dart';
import '../widgets/edit_profile_dialog.dart';
import '../widgets/language_selector_dialog.dart';
import '../widgets/settings_tile.dart';
import '../widgets/theme_segmented_control.dart';

/// Settings, redesigned (Nov 17, 2026): gradient profile header,
/// sections grouped into rounded cards, Light/Dark as a segmented
/// control, live backend status, and a red Danger Zone for the
/// destructive actions.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  BackendStatus _backendStatus = BackendStatus.checking;
  bool _isWakingUp = false;
  bool _backendNotReady = false;

  @override
  void initState() {
    super.initState();
    _checkBackend();
  }

  Future<void> _checkBackend() async {
    setState(() {
      _backendStatus = BackendStatus.checking;
      _isWakingUp = false;
      _backendNotReady = false;
    });
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      if (_backendStatus == BackendStatus.checking) {
        setState(() {
          _isWakingUp = true;
          _backendStatus = BackendStatus.wakingUp;
        });
      }
    });
    final client = DirectHttpClient.create();
    try {
      final response = await client
          .get(Uri.parse('${ApiConstants.baseUrl}/health'))
          .timeout(const Duration(seconds: 60));
      if (!mounted) return;
      bool modelLoaded = false;
      try {
        final body = json.decode(response.body);
        if (body is Map<String, dynamic>) {
          modelLoaded = body['model_loaded'] == true;
        }
      } catch (_) {}
      setState(() {
        _isWakingUp = false;
        if (response.statusCode == 200 && modelLoaded) {
          _backendStatus = BackendStatus.connected;
          _backendNotReady = false;
        } else if (response.statusCode == 200) {
          _backendStatus = BackendStatus.unreachable;
          _backendNotReady = true;
        } else {
          _backendStatus = BackendStatus.unreachable;
          _backendNotReady = false;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isWakingUp = false;
        _backendStatus = BackendStatus.unreachable;
        _backendNotReady = false;
      });
    } finally {
      client.close();
    }
  }

  void _showAboutDialog(BuildContext context) {
    final loc = AppLocalizations.of(context);
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon:
          const Icon(Icons.eco_rounded, size: 44, color: AppColors.primary),
      children: [
        const SizedBox(height: 12),
        Text(
          loc.translate('about_body'),
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  void _showLogoutConfirmDialog(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        elevation: 0,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.error, AppColors.errorStrong],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                loc.translate('logout_confirm_title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                loc.translate('logout_confirm_body'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.error, AppColors.errorStrong],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.error.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _logout(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            loc.translate('logout_label'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                child: Text(
                  loc.translate('btn_cancel'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
    await context.read<AuthProvider>().logout();
    if (context.mounted) Navigator.of(context).pop();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(isEntry: true),
        ),
        (route) => false,
      );
    }
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final passwordController = TextEditingController();
    var isDeleting = false;
    String? dialogError;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(loc.translate('delete_account_confirm_title')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.translate('delete_account_confirm_body'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: loc.translate('current_password_label'),
                    errorText: dialogError,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (isDeleting)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed:
                    isDeleting ? null : () => Navigator.of(ctx).pop(),
                child: Text(loc.translate('btn_cancel')),
              ),
              TextButton(
                onPressed: isDeleting
                    ? null
                    : () async {
                        final password = passwordController.text;
                        if (password.isEmpty) {
                          setDialogState(() {
                            dialogError = loc.translate('err_password_required');
                          });
                          return;
                        }
                        setDialogState(() {
                          isDeleting = true;
                          dialogError = null;
                        });
                        final auth = context.read<AuthProvider>();
                        final ok = await auth.deleteAccount(
                          password: password,
                        );
                        if (!ctx.mounted) return;
                        if (ok) {
                          Navigator.of(ctx).pop();
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const LoginScreen(isEntry: true),
                              ),
                              (route) => false,
                            );
                          }
                        } else {
                          setDialogState(() {
                            isDeleting = false;
                            dialogError = auth.errorMessage ??
                                loc.translate('error_general');
                          });
                        }
                      },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
                child: Text(
                  loc.translate('delete_account_title'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    ).whenComplete(passwordController.dispose);
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isGuest = auth.isGuest;
    final currentLocale = context.watch<LanguageNotifier>().locale;
    final themeMode = context.watch<ThemeModeNotifier>().themeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.translate('settings_title'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.gold : AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile header on a brand gradient
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      backgroundImage: user?.photoUrl != null
                          ? NetworkImage(user!.photoUrl!)
                          : null,
                      child: user?.photoUrl == null
                          ? Text(
                              user != null && user.fullName.isNotEmpty
                                  ? user.fullName[0].toUpperCase()
                                  : (isGuest ? 'G' : 'F'),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ??
                                (isGuest
                                    ? loc.translate('guest_label')
                                    : loc.translate('farmer_label')),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ??
                                (isGuest
                                    ? loc.translate('guest_browsing')
                                    : 'farmer@tomatodoc.ai'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (user == null)
                      Expanded(
                        child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            loc.translate('btn_login'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (user != null && auth.hasPendingEmailChange) ...[
                _buildNoticeBanner(
                  icon: Icons.mark_email_unread_outlined,
                  message: loc
                      .translate('email_change_pending')
                      .replaceAll('{email}', auth.pendingEmail ?? ''),
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
              ],
              if (user != null &&
                  !auth.hasPendingEmailChange &&
                  !auth.isEmailVerified) ...[
                _buildNoticeBanner(
                  icon: Icons.mark_email_read_outlined,
                  message: loc
                      .translate('email_not_verified')
                      .replaceAll('{email}', user.email),
                  isDark: isDark,
                  actionLabel: loc.translate('resend_label'),
                  onAction: () async {
                    final ok = await context
                        .read<AuthProvider>()
                        .resendVerificationEmail();
                    if (!context.mounted) return;
                    _showSnackBar(
                      context,
                      ok
                          ? loc.translate('verification_email_sent')
                          : (auth.errorMessage ??
                              loc.translate('verification_email_failed')),
                      error: !ok,
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],

              // Theme & Appearance — segmented Light / Dark
              _buildSectionTitle(loc.translate('theme_section')),
              ThemeSegmentedControl(
                mode: themeMode,
                isDark: isDark,
                onChanged: (mode) =>
                    context.read<ThemeModeNotifier>().setThemeMode(mode),
              ),
              const SizedBox(height: 20),

              // Language
              _buildSectionTitle(loc.translate('language_section')),
              _groupedCard([
                SettingsTile(
                  grouped: true,
                  icon: Icons.translate_rounded,
                  title: loc.translate('switch_language'),
                  subtitle: _getLangName(currentLocale.languageCode),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const LanguageSelectorDialog(),
                    );
                  },
                ),
              ]),
              const SizedBox(height: 20),

              // Backend / Server — URL + live status
              _buildSectionTitle(loc.translate('backend_section')),
              _groupedCard([
                SettingsTile(
                  grouped: true,
                  icon: Icons.dns_outlined,
                  title: loc.translate('backend_url_label'),
                  subtitle: ApiConstants.baseUrl,
                  onTap: () async {
                    await BackendUrlDialog.show(context);
                    if (context.mounted) setState(() {});
                    _checkBackend();
                  },
                ),
                BackendStatusRow(
                  status: _backendStatus,
                  onRefresh: _checkBackend,
                ),
                if (BackendConfig.isCustomUrlSet)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.warning,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${loc.translate('backend_custom_warning_prefix')} ${BackendConfig.customBaseUrl}. ${loc.translate('backend_custom_warning_suffix')}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warning,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_isWakingUp &&
                    _backendStatus == BackendStatus.wakingUp)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      'Waking up… The free server sleeps when idle — this can take up to a minute.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                if (_backendNotReady)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      'Backend answered but the AI model is not loaded yet — not ready.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 20),

              // Application Info
              _buildSectionTitle(loc.translate('app_info_section')),
              _groupedCard([
                SettingsTile(
                  grouped: true,
                  icon: Icons.info_outline_rounded,
                  title: loc.translate('about_label'),
                  subtitle: 'TOMATODOC AI System',
                  onTap: () => _showAboutDialog(context),
                ),
                SettingsTile(
                  grouped: true,
                  icon: Icons.verified_outlined,
                  title: loc.translate('version_label'),
                  subtitle: AppConstants.appVersion,
                ),
              ]),
              const SizedBox(height: 20),

              // Account
              if (user != null) ...[
                _buildSectionTitle(loc.translate('account_section')),
                _groupedCard([
                  SettingsTile(
                    grouped: true,
                    icon: Icons.edit_outlined,
                    title: loc.translate('edit_profile'),
                    subtitle: user.fullName,
                    onTap: () => EditProfileDialog.show(context),
                  ),
                ]),
                const SizedBox(height: 20),
              ],

              // Danger Zone — Logout, red tinted
              if (user != null || isGuest) ...[
                _buildSectionTitle(
                  loc.translate('danger_zone'),
                  color: AppColors.error,
                ),
                AppCard(
                  padding: EdgeInsets.zero,
                  backgroundColor: isDark
                      ? AppColors.error.withValues(alpha: 0.12)
                      : AppColors.errorLight,
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.35),
                  ),
                  child: Column(
                    children: [
                      SettingsTile(
                        grouped: true,
                        icon: Icons.logout_rounded,
                        title: loc.translate('logout_label'),
                        iconColor: AppColors.error,
                        textColor: AppColors.error,
                        onTap: () => _showLogoutConfirmDialog(context),
                      ),
                      if (user != null)
                        Divider(
                          height: 1,
                          indent: 68,
                          endIndent: 16,
                          color: AppColors.error.withValues(alpha: 0.35),
                        ),
                      if (user != null)
                        SettingsTile(
                          grouped: true,
                          icon: Icons.delete_forever_rounded,
                          title: loc.translate('delete_account_title'),
                          subtitle:
                              loc.translate('delete_account_subtitle'),
                          iconColor: AppColors.error,
                          textColor: AppColors.error,
                          onTap: () => _showDeleteAccountDialog(context),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// A rounded card holding several tiles separated by dividers.
  Widget _groupedCard(List<Widget> tiles) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i < tiles.length - 1)
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: isDark
                    ? AppColors.darkCardBorder
                    : AppColors.cardBorder,
              ),
          ],
        ],
      ),
    );
  }

  String _getLangName(String code) {
    switch (code) {
      case 'ur':
        return 'اردو (Urdu)';
      case 'ur_roman':
        return 'Roman Urdu (Aasan Urdu)';
      case 'sd':
        return 'سنڌي (Sindhi)';
      case 'pa':
        return 'پنجابی (Punjabi)';
      case 'ps':
        return 'پښتو (Pashto)';
      default:
        return 'English (Default)';
    }
  }

  Widget _buildNoticeBanner({
    required IconData icon,
    required String message,
    required bool isDark,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color ?? AppColors.textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
