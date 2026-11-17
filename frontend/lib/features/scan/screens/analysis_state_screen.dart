import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../widgets/scanning_animation.dart';

class AnalysisStateScreen extends StatelessWidget {
  final File? imageFile;
  final Uint8List? imageBytes;
  final String currentStep;

  const AnalysisStateScreen({
    super.key,
    this.imageFile,
    this.imageBytes,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Preview Box
                Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? AppColors.gold : AppColors.primary,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? AppColors.gold.withValues(alpha: 0.25) : AppColors.shadow,
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: imageBytes != null
                        ? Image.memory(
                            imageBytes!,
                            fit: BoxFit.cover,
                          )
                        : (imageFile != null
                            ? Image.file(
                                imageFile!,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: isDark ? AppColors.darkCardBorder : AppColors.primaryLight,
                                child: Icon(
                                  Icons.eco_rounded,
                                  color: isDark ? AppColors.gold : AppColors.primary,
                                  size: 64,
                                ),
                              )),
                  ),
                ),
                const SizedBox(height: 36),

                // Animated Indicator & Step Status
                ScanningAnimation(stepMessage: currentStep),
                const SizedBox(height: 14),

                Text(
                  loc.translate('please_wait'),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textMuted : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
