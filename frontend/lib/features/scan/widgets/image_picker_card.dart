import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'image_source_tile.dart';

/// Scan screen image area. Empty state: a tinted dropzone-style card
/// with a gradient camera icon and two big source tiles (Camera /
/// Gallery). Selected state: the photo preview with a remove button.
class ImagePickerCard extends StatelessWidget {
  final File? selectedImage;
  final Uint8List? imageBytes;
  final Function(ImageSource) onPickImage;
  final VoidCallback onRemoveImage;

  const ImagePickerCard({
    super.key,
    this.selectedImage,
    this.imageBytes,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final hasImage = imageBytes != null || selectedImage != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (hasImage) {
      return Stack(
        children: [
          Container(
            height: 280,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: imageBytes != null
                  ? Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      selectedImage!,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            top: 12,
            end: 12,
            child: CircleAvatar(
              backgroundColor: Colors.black.withValues(alpha: 0.6),
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                tooltip: 'Remove image',
                onPressed: onRemoveImage,
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkCard
            : AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.add_a_photo_rounded,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            loc.translate('scan_instructions'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ImageSourceTile(
                  icon: Icons.camera_alt_rounded,
                  title: loc.translate('camera_label'),
                  subtitle: loc.translate('take_photo_sub'),
                  filled: true,
                  onTap: () => onPickImage(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ImageSourceTile(
                  icon: Icons.photo_library_rounded,
                  title: loc.translate('gallery_label'),
                  subtitle: loc.translate('gallery_sub'),
                  onTap: () => onPickImage(ImageSource.gallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            loc.translate('supported_formats'),
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
