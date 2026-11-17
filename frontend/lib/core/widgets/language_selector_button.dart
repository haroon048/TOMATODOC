import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../features/settings/widgets/language_selector_dialog.dart';
import '../constants/app_constants.dart';
import '../localization/app_language.dart';

class LanguageSelectorButton extends ConsumerWidget {
  final bool isCompact;

  const LanguageSelectorButton({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);
    final langInfo = _getLangInfo(currentLocale.languageCode);

    if (isCompact) {
      return IconButton(
        icon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(langInfo['flag']!, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                langInfo['short']!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        tooltip: 'Change Language',
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const LanguageSelectorDialog(),
          );
        },
      );
    }

    return ActionChip(
      avatar: Text(langInfo['flag']!, style: const TextStyle(fontSize: 16)),
      label: Text(
        langInfo['name']!,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryDark,
        ),
      ),
      backgroundColor: AppColors.primaryLight,
      side: const BorderSide(color: AppColors.primary, width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: () {
        showDialog(
          context: context,
          builder: (_) => const LanguageSelectorDialog(),
        );
      },
    );
  }

  Map<String, String> _getLangInfo(String code) {
    switch (code) {
      case AppConstants.langUrdu:
        return {'flag': '🇵🇰', 'name': 'اردو', 'short': 'اردو'};
      case AppConstants.langRomanUrdu:
        return {'flag': '💬', 'name': 'Roman', 'short': 'Roman'};
      case AppConstants.langSindhi:
        return {'flag': '🌾', 'name': 'سنڌي', 'short': 'سنڌي'};
      case AppConstants.langPunjabi:
        return {'flag': '🚜', 'name': 'پنجابی', 'short': 'پنجابی'};
      case AppConstants.langPashto:
        return {'flag': '🏔️', 'name': 'پښتو', 'short': 'پښتو'};
      default:
        return {'flag': '🇬🇧', 'name': 'English', 'short': 'EN'};
    }
  }
}

