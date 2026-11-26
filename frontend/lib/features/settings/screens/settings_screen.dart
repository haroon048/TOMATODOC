import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_provider.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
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
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  BackendStatus _backendStatus = BackendStatus.checking;

  @override
  void initState() {
    super.initState();
    _checkBackend();
  }

  Future<void> _checkBackend() async {
    setState(() => _backendStatus = BackendStatus.checking);
    final client = DirectHttpClient.create();
    try {
      final response = await client
          .get(Uri.parse('${ApiConstants.baseUrl}/health'))
          .timeout(const Duration(seconds: 3));
      if (!mounted) return;
      setState(() => _backendStatus = response.statusCode == 200
          ? BackendStatus.connected
          : BackendStatus.unreachable);
    } catch (_) {
      if (!mounted) return;
      setState(() => _backendStatus = BackendStatus.unreachable);
    } finally {
      client.close();
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon:
          const Icon(Icons.eco_rounded, size: 44, color: AppColors.primary),
      children: [
        const SizedBox(height: 12),
        const Text(
          'TomatoDoc is an AI-powered tomato leaf disease detection application built for precision agriculture, crop management, and academic research.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
                    colors: [AppColors.error, Color(0xFFDC2626)],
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
                      colors: [AppColors.error, Color(0xFFDC2626)],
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isGuest = auth.isGuest;
    final currentLocale = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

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
                                (isGuest ? 'Guest' : 'TomatoDoc Farmer'),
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
                                    ? 'Browsing as guest'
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
                      InkWell(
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
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Theme & Appearance — segmented Light / Dark
              _buildSectionTitle('Theme & Appearance (موڈ منتخب کریں)'),
              ThemeSegmentedControl(
                mode: themeMode,
                isDark: isDark,
                onChanged: (mode) =>
                    ref.read(themeModeProvider.notifier).setThemeMode(mode),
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
                  child: SettingsTile(
                    grouped: true,
                    icon: Icons.logout_rounded,
                    title: loc.translate('logout_label'),
                    iconColor: AppColors.error,
                    textColor: AppColors.error,
                    onTap: () => _showLogoutConfirmDialog(context),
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

  Widget _buildSectionTitle(String title, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title.toUpperCase(),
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
