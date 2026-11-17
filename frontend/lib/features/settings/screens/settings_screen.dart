// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../widgets/backend_url_dialog.dart';
import '../widgets/change_password_dialog.dart';
import '../widgets/edit_profile_dialog.dart';
import '../../history/providers/history_provider.dart';
import '../widgets/language_selector_dialog.dart';
import '../widgets/settings_tile.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('confirm_clear_title')),
        content: Text(loc.translate('confirm_clear_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('btn_cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              await ref.read(historyProvider.notifier).clearAll();
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('btn_clear')),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: const Icon(Icons.eco_rounded, size: 44, color: AppColors.primary),
      children: [
        const SizedBox(height: 12),
        const Text(
          'TomatoDoc is an AI-powered tomato leaf disease detection application built for precision agriculture, crop management, and academic research.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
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
        title: Text(loc.translate('settings_title')),
        actions: const [
          ThemeToggleButton(isCompact: true),
          LanguageSelectorButton(isCompact: true),
          SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Profile Card
              AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        user != null && user.fullName.isNotEmpty
                            ? user.fullName[0].toUpperCase()
                            : (isGuest ? 'G' : 'F'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ??
                                (isGuest ? 'Guest' : 'TomatoDoc Farmer'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ??
                                (isGuest
                                    ? 'Browsing as guest'
                                    : 'farmer@tomatodoc.ai'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (user == null)
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          );
                        },
                        child: Text(loc.translate('btn_login')),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section: Theme & Appearance (Light / Dark Mode Toggle)
              _buildSectionTitle('Theme & Appearance (موڈ منتخب کریں)'),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: isDark ? AppColors.gold : AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isDark ? 'Dark Mode (ڈارک موڈ)' : 'Light Mode (لائٹ موڈ)',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isDark ? 'Active: Eye-friendly dark' : 'Active: Crisp bright theme',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isDark,
                      activeColor: AppColors.primary,
                      activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
                      onChanged: (_) {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Section: Language
              _buildSectionTitle(loc.translate('language_section')),
              SettingsTile(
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
              const SizedBox(height: 20),

              // Section: Data
              _buildSectionTitle(loc.translate('data_section')),
              SettingsTile(
                icon: Icons.delete_outline_rounded,
                title: loc.translate('clear_history_label'),
                iconColor: AppColors.error,
                textColor: AppColors.error,
                onTap: () => _showClearHistoryDialog(context, ref),
              ),
              const SizedBox(height: 20),

              // Section: Backend / Server
              _buildSectionTitle(loc.translate('backend_section')),
              SettingsTile(
                icon: Icons.dns_outlined,
                title: loc.translate('backend_url_label'),
                subtitle: ApiConstants.baseUrl,
                onTap: () async {
                  await BackendUrlDialog.show(context);
                  if (context.mounted) setState(() {});
                },
              ),
              const SizedBox(height: 20),

              // Section: Application Info
              _buildSectionTitle(loc.translate('app_info_section')),
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: loc.translate('about_label'),
                subtitle: 'TOMATODOC AI System',
                onTap: () => _showAboutDialog(context),
              ),
              SettingsTile(
                icon: Icons.verified_outlined,
                title: loc.translate('version_label'),
                subtitle: AppConstants.appVersion,
              ),

              if (user != null || isGuest) ...[
                const SizedBox(height: 20),
                _buildSectionTitle(loc.translate('account_section')),
                if (user != null) ...[
                  SettingsTile(
                    icon: Icons.edit_outlined,
                    title: loc.translate('edit_profile'),
                    subtitle: user.fullName,
                    onTap: () => EditProfileDialog.show(context),
                  ),
                  SettingsTile(
                    icon: Icons.lock_outline_rounded,
                    title: loc.translate('change_password'),
                    subtitle: loc.translate('change_password_sub'),
                    onTap: () => ChangePasswordDialog.show(context),
                  ),
                ],
                SettingsTile(
                  icon: Icons.logout_rounded,
                  title: loc.translate('logout_label'),
                  iconColor: AppColors.error,
                  textColor: AppColors.error,
                  onTap: () async {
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
                  },
                ),
              ],
            ],
          ),
        ),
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
