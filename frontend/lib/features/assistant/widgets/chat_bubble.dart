import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../models/chat_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isDark;
  final VoidCallback onSpeak;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isDark,
    required this.onSpeak,
  });

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return AppColors.severityHigh;
      case 'medium':
        return AppColors.severityMedium;
      case 'none':
        return AppColors.severityNone;
      default:
        return AppColors.severityLow;
    }
  }

  Widget _buildDiseaseCard(BuildContext context) {
    final disease = message.disease!;
    final cardBg = isDark ? AppColors.darkCard : AppColors.surface;
    final border = isDark ? AppColors.darkCardBorder : AppColors.cardBorder;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final bodyColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  disease.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _severityColor(disease.severity).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  disease.severity,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _severityColor(disease.severity),
                  ),
                ),
              ),
            ],
          ),
          if (disease.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              disease.description,
              style: TextStyle(fontSize: 13, color: bodyColor),
            ),
          ],
          if (disease.recommendations.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...disease.recommendations.map(
              (rec) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(fontSize: 13, color: bodyColor),
                    ),
                    Expanded(
                      child: Text(
                        rec,
                        style: TextStyle(fontSize: 13, color: bodyColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bubbleColor = message.isUser
        ? AppColors.primary
        : (isDark ? AppColors.darkCard : AppColors.surface);
    final textColor = message.isUser
        ? Colors.white
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final border = isDark ? AppColors.darkCardBorder : AppColors.cardBorder;
    return Align(
      alignment:
          message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
          border: message.isUser
              ? null
              : Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(fontSize: 15, color: textColor, height: 1.4),
            ),
            if (message.disease != null) _buildDiseaseCard(context),
            if (!message.isUser)
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: onSpeak,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Icon(
                      Icons.volume_up_rounded,
                      size: 18,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
