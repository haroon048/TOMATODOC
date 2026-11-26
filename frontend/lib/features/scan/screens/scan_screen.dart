import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../diagnosis/screens/diagnosis_result_screen.dart';
import '../providers/scan_provider.dart';
import '../widgets/image_picker_card.dart';
import '../widgets/image_source_tile.dart';
import '../widgets/invalid_tomato_dialog.dart';
import '../widgets/scan_guidance_card.dart';
import 'analysis_state_screen.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  Future<void> _handleStartAnalysis(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final currentLocale = ref.read(languageProvider);
    final notifier = ref.read(scanProvider.notifier);

    final result = await notifier.analyzeImage(currentLocale.languageCode);

    if (!context.mounted) return;

    if (result == null &&
        !ref.read(scanProvider).isAnalyzing &&
        ref.read(scanProvider).errorMessage == null) {
      return;
    }

    if (result != null && result.isTomatoValid && result.prediction != null) {
      final scanState = ref.read(scanProvider);
      final imageFile = scanState.selectedImage;
      final imageBytes = scanState.imageBytes;
      notifier.clearSelectedImage();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DiagnosisResultScreen(
            result: result,
            imageFile: imageFile,
            imageBytes: imageBytes,
          ),
        ),
      );
    } else if (result != null && result.imageValid == false) {
      // Invalid Tomato Image Gatekeeper state
      final isUnsupportedPlant = result.status == 'invalid_image' &&
          (result.message.toLowerCase().contains('unsupported plant') ||
              (result.detectedSubject != null &&
                  result.detectedSubject!.isNotEmpty &&
                  !result.detectedSubject!.toLowerCase().contains('screenshot') &&
                  !result.detectedSubject!.toLowerCase().contains('ui')));

      final title = isUnsupportedPlant ? 'Unsupported Plant' : 'Invalid Image';
      final message = result.message.isNotEmpty
          ? result.message
          : 'This image does not appear to contain a tomato plant or tomato leaf.\nPlease upload a clear image of a tomato leaf for disease detection.';

      InvalidTomatoDialog.show(
        context: context,
        isServiceError: false,
        title: title,
        message: message,
        detectedSubject: result.detectedSubject,
        onTryAnother: () {
          ref.read(scanProvider.notifier).clearSelectedImage();
        },
      );
    } else if (result != null && result.status == 'validation_service_error') {
      // Validation Service Error / Timeout
      final isTimeout = result.message.toLowerCase().contains('timed out');
      final title = isTimeout ? 'Analysis Timed Out' : 'Unable to Analyze Image';
      final message = result.message.isNotEmpty
          ? result.message
          : 'We couldn\'t verify the image right now.\nPlease check your connection and try again.';

      InvalidTomatoDialog.show(
        context: context,
        isServiceError: true,
        title: title,
        message: message,
        onTryAnother: () {
          ref.read(scanProvider.notifier).clearSelectedImage();
        },
        onRetry: () => _handleStartAnalysis(context, ref),
      );
    } else {
      final errorMsg = ref.read(scanProvider).errorMessage;
      final displayError = errorMsg ?? loc.translate('error_network');

      InvalidTomatoDialog.show(
        context: context,
        isServiceError: true,
        title: 'Unable to Analyze Image',
        message: displayError,
        onTryAnother: () {
          ref.read(scanProvider.notifier).clearSelectedImage();
        },
        onRetry: () => _handleStartAnalysis(context, ref),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final scanState = ref.watch(scanProvider);
    final hasSelectedImage = scanState.selectedImage != null || scanState.imageBytes != null;

    if (scanState.isAnalyzing) {
      return AnalysisStateScreen(
        imageFile: scanState.selectedImage,
        imageBytes: scanState.imageBytes,
        currentStep: scanState.currentStep ?? loc.translate('analyzing_title'),
        onCancel: () => ref.read(scanProvider.notifier).cancelAnalysis(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('scan_title')),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Guidance Card
              const ScanGuidanceCard(),
              const SizedBox(height: 20),

              // Image Picker Area / Selected Image Preview
              ImagePickerCard(
                selectedImage: scanState.selectedImage,
                imageBytes: scanState.imageBytes,
                onPickImage: (source) {
                  ref.read(scanProvider.notifier).pickImage(source, context: context);
                },
                onRemoveImage: () {
                  ref.read(scanProvider.notifier).clearSelectedImage();
                },
              ),
              const SizedBox(height: 24),

              // Actions when image selected
              if (hasSelectedImage) ...[
                Row(
                  children: [
                    Expanded(
                      child: ImageSourceTile(
                        icon: Icons.camera_alt_rounded,
                        title: loc.translate('camera_label'),
                        subtitle: loc.translate('take_photo_sub'),
                        filled: true,
                        onTap: () {
                          ref.read(scanProvider.notifier).pickImage(ImageSource.camera, context: context);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ImageSourceTile(
                        icon: Icons.photo_library_rounded,
                        title: loc.translate('gallery_label'),
                        subtitle: loc.translate('gallery_sub'),
                        onTap: () {
                          ref.read(scanProvider.notifier).pickImage(ImageSource.gallery, context: context);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppButton(
                  text: loc.translate('btn_analyze_leaf').toUpperCase(),
                  icon: Icons.psychology_rounded,
                  onPressed: () => _handleStartAnalysis(context, ref),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
