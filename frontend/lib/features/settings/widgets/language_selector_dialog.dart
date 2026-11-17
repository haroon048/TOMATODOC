import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';

class LanguageSelectorDialog extends ConsumerWidget {
  const LanguageSelectorDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final currentLocale = ref.watch(languageProvider);

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.translate_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(loc.translate('switch_language')),
        ],
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption(
                context,
                ref,
                flag: '🇬🇧',
                label: 'English',
                subLabel: 'English (Default)',
                langCode: AppConstants.langEnglish,
                isSelected: currentLocale.languageCode == AppConstants.langEnglish,
              ),
              const SizedBox(height: 8),
              _buildLanguageOption(
                context,
                ref,
                flag: '🇵🇰',
                label: 'اردو',
                subLabel: 'Urdu (پاکستان)',
                langCode: AppConstants.langUrdu,
                isSelected: currentLocale.languageCode == AppConstants.langUrdu,
              ),
              const SizedBox(height: 8),
              _buildLanguageOption(
                context,
                ref,
                flag: '💬',
                label: 'Roman Urdu',
                subLabel: 'Aasan Urdu (English Script)',
                langCode: AppConstants.langRomanUrdu,
                isSelected: currentLocale.languageCode == AppConstants.langRomanUrdu,
              ),
              const SizedBox(height: 8),
              _buildLanguageOption(
                context,
                ref,
                flag: '🌾',
                label: 'سنڌي',
                subLabel: 'Sindhi (سنڌ)',
                langCode: AppConstants.langSindhi,
                isSelected: currentLocale.languageCode == AppConstants.langSindhi,
              ),
              const SizedBox(height: 8),
              _buildLanguageOption(
                context,
                ref,
                flag: '🚜',
                label: 'پنجابی',
                subLabel: 'Punjabi (پنجاب)',
                langCode: AppConstants.langPunjabi,
                isSelected: currentLocale.languageCode == AppConstants.langPunjabi,
              ),
              const SizedBox(height: 8),
              _buildLanguageOption(
                context,
                ref,
                flag: '🏔️',
                label: 'پښتو',
                subLabel: 'Pashto (خیبر پښتونخوا)',
                langCode: AppConstants.langPashto,
                isSelected: currentLocale.languageCode == AppConstants.langPashto,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(loc.translate('btn_cancel')),
        ),
      ],
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    WidgetRef ref, {
    required String flag,
    required String label,
    required String subLabel,
    required String langCode,
    required bool isSelected,
  }) {
    return Material(
      color: isSelected ? AppColors.primaryLight : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.cardBorder,
        ),
      ),
      child: ListTile(
        onTap: () {
          ref.read(languageProvider.notifier).setLanguage(langCode);
          Navigator.of(context).pop();
        },
        leading: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.background,
            shape: BoxShape.circle,
          ),
          child: Text(
            flag,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subLabel,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
            : null,
      ),
    );
  }
}
