import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../screens/assistant_chat_screen.dart';

class AssistantFab extends StatelessWidget {
  const AssistantFab({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return FloatingActionButton(
      heroTag: 'assistant_fab',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AssistantChatScreen(),
          ),
        );
      },
      backgroundColor: AppColors.primaryDark,
      tooltip: loc.translate('assistant_title'),
      child: const Icon(Icons.chat_rounded, color: Colors.white, size: 28),
    );
  }
}
