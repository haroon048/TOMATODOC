// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

bool get isWebCameraSupported {
  return html.window.navigator.mediaDevices != null;
}

Future<Uint8List?> capturePhotoFromWeb(BuildContext context) async {
  if (!isWebCameraSupported) {
    throw Exception('Camera not supported on this browser');
  }

  html.MediaStream? stream;
  try {
    stream = await html.window.navigator.mediaDevices!.getUserMedia({
      'video': {
        'facingMode': {'ideal': 'environment'},
        'width': {'ideal': 1280},
        'height': {'ideal': 720},
      },
      'audio': false,
    });
  } catch (e) {
    rethrow;
  }

  final video = html.VideoElement()
    ..autoplay = true
    ..muted = true
    ..setAttribute('playsinline', 'true')
    ..style.width = '100%'
    ..style.height = '100%'
    ..style.objectFit = 'cover';

  video.srcObject = stream;

  final viewType = 'web-cam-${DateTime.now().microsecondsSinceEpoch}';
  ui_web.platformViewRegistry.registerViewFactory(
    viewType,
    (int viewId) => video,
  );

  final completer = Completer<Uint8List?>();

  if (!context.mounted) {
    stream.getTracks().forEach((track) => track.stop());
    return null;
  }

  await showDialog<Uint8List?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;

      return Dialog(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Capture Tomato Leaf',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      Navigator.of(ctx).pop(null);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Container(
                    color: Colors.black,
                    child: HtmlElementView(viewType: viewType),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop(null);
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.camera_rounded, size: 22),
                      label: const Text(
                        'Take Photo',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        try {
                          final canvas = html.CanvasElement(
                            width: video.videoWidth > 0 ? video.videoWidth : 1280,
                            height: video.videoHeight > 0 ? video.videoHeight : 720,
                          );
                          final ctx2d = canvas.context2D;
                          ctx2d.drawImage(video, 0, 0);
                          final dataUrl = canvas.toDataUrl('image/jpeg', 0.92);
                          final base64Str = dataUrl.split(',').last;
                          final bytes = base64Decode(base64Str);
                          completer.complete(bytes);
                        } catch (e) {
                          completer.complete(null);
                        }
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  // Stop camera tracks cleanly
  stream.getTracks().forEach((track) {
    try {
      track.stop();
    } catch (_) {}
  });

  if (!completer.isCompleted) {
    completer.complete(null);
  }

  return completer.future;
}
