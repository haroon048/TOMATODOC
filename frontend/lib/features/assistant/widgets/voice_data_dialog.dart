import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';

class VoiceDataDialog extends StatelessWidget {
  final VoidCallback onOpenSettings;
  final VoidCallback onContinueInEnglish;

  const VoiceDataDialog({
    super.key,
    required this.onOpenSettings,
    required this.onContinueInEnglish,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.volume_off_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(loc.translate('voice_dialog_title')),
          ),
        ],
      ),
      content: Text(
        loc.translate('voice_dialog_body'),
        style: const TextStyle(height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onContinueInEnglish();
          },
          child: Text(loc.translate('voice_dialog_use_english')),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onOpenSettings();
          },
          child: Text(loc.translate('voice_dialog_open_settings')),
        ),
      ],
    );
  }
}
