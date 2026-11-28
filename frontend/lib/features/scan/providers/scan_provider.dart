import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/prediction_result.dart';
import '../../../services/ai_service.dart';
import '../../../services/backend_warmup_service.dart';
import '../../../services/camera/web_camera_helper.dart';
import '../widgets/invalid_tomato_dialog.dart';

class ScanState {
  final File? selectedImage;
  final Uint8List? imageBytes;
  final String? imageName;
  final bool isAnalyzing;
  final String? currentStep;
  final PredictionResult? result;
  final String? errorMessage;

  ScanState({
    this.selectedImage,
    this.imageBytes,
    this.imageName,
    this.isAnalyzing = false,
    this.currentStep,
    this.result,
    this.errorMessage,
  });

  ScanState copyWith({
    File? selectedImage,
    Uint8List? imageBytes,
    String? imageName,
    bool? isAnalyzing,
    String? currentStep,
    PredictionResult? result,
    String? errorMessage,
    bool clearImage = false,
    bool clearResult = false,
    bool clearError = false,
    bool clearStep = false,
  }) {
    return ScanState(
      selectedImage: clearImage ? null : (selectedImage ?? this.selectedImage),
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      imageName: clearImage ? null : (imageName ?? this.imageName),
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      currentStep: clearStep ? null : (currentStep ?? this.currentStep),
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ScanNotifier extends ChangeNotifier {
  final AIService _aiService;
  final BackendWarmupService? warmupService;
  final Duration stage2After;
  final Duration stage3After;
  final ImagePicker _picker = ImagePicker();
  int _analysisToken = 0;
  Timer? _stageTimer2;
  Timer? _stageTimer3;
  ScanState _state = ScanState();

  ScanState get state => _state;

  set state(ScanState value) {
    _state = value;
    notifyListeners();
  }

  ScanNotifier(
    this._aiService, {
    this.warmupService,
    this.stage2After = const Duration(seconds: 8),
    this.stage3After = const Duration(seconds: 20),
  }) {
    warmupService?.warmUp();
  }

  @override
  void dispose() {
    _cancelStageTimers();
    super.dispose();
  }

  void _startStageTimers(int token) {
    _cancelStageTimers();
    _stageTimer2 = Timer(stage2After, () {
      if (token != _analysisToken) return;
      state = state.copyWith(currentStep: 'analysis_step_analyzing');
    });
    _stageTimer3 = Timer(stage3After, () {
      if (token != _analysisToken) return;
      state = state.copyWith(currentStep: 'analysis_step_waiting');
    });
  }

  void _cancelStageTimers() {
    _stageTimer2?.cancel();
    _stageTimer3?.cancel();
    _stageTimer2 = null;
    _stageTimer3 = null;
  }

  Future<void> pickImage(ImageSource source, {BuildContext? context}) async {
    try {
      // 1. On Web with Camera source: use browser camera capture mechanism if supported
      if (kIsWeb &&
          source == ImageSource.camera &&
          isWebCameraSupported &&
          context != null &&
          context.mounted) {
        final bytes = await capturePhotoFromWeb(context);
        if (bytes != null) {
          state = state.copyWith(
            selectedImage: null,
            imageBytes: bytes,
            imageName:
                'camera_photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
            clearResult: true,
            clearError: true,
          );
        }
        // If user cancelled web camera dialog, remain on scan screen with no error
        return;
      }

      // 2. Mobile Camera/Gallery or Web Gallery file picker
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 88,
        requestFullMetadata: false,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        File? localFile;
        if (!kIsWeb) {
          try {
            localFile = File(pickedFile.path);
          } catch (_) {}
        }

        state = state.copyWith(
          selectedImage: localFile,
          imageBytes: bytes,
          imageName: pickedFile.name,
          clearResult: true,
          clearError: true,
        );
      }
      // If user cancelled, pickedFile is null -> remain on scan screen without error
    } catch (e) {
      if (context != null && context.mounted) {
        if (source == ImageSource.camera) {
          InvalidTomatoDialog.show(
            context: context,
            isServiceError: true,
            title: 'Unable to Open Camera',
            message: 'Please check camera permissions and try again.',
            onTryAnother: () {},
            onRetry: () => pickImage(source, context: context),
          );
        } else {
          InvalidTomatoDialog.show(
            context: context,
            isServiceError: true,
            title: 'Unable to Open Gallery',
            message: 'Please try again.',
            onTryAnother: () {},
            onRetry: () => pickImage(source, context: context),
          );
        }
      } else {
        state = state.copyWith(
          errorMessage: source == ImageSource.camera
              ? 'Unable to Open Camera. Please check camera permissions and try again.'
              : 'Unable to Open Gallery. Please try again.',
        );
      }
    }
  }

  void selectSampleImage(Uint8List bytes, String name) {
    state = state.copyWith(
      selectedImage: null,
      imageBytes: bytes,
      imageName: name,
      clearResult: true,
      clearError: true,
    );
  }

  void clearSelectedImage() {
    _cancelStageTimers();
    _analysisToken++;
    state = ScanState();
  }

  void cancelAnalysis() {
    _aiService.cancelCurrentRequest();
    _cancelStageTimers();
    _analysisToken++;
    state = state.copyWith(
      isAnalyzing: false,
      clearStep: true,
    );
  }

  Future<PredictionResult?> analyzeImage([String langCode = 'en']) async {
    if (state.selectedImage == null && state.imageBytes == null) return null;

    final token = ++_analysisToken;

    state = state.copyWith(
      isAnalyzing: true,
      currentStep: 'analysis_step_checking',
      clearError: true,
    );
    _startStageTimers(token);

    try {
      final result = await _aiService.predictDisease(
        imageFile: state.selectedImage,
        imageBytes: state.imageBytes,
        filename: state.imageName ?? 'leaf_image.jpg',
        langCode: langCode,
      );

      if (token != _analysisToken) return null;

      _cancelStageTimers();

      // Check validation outcome from the gateway
      if (result.imageValid == false ||
          result.status == 'invalid_image' ||
          result.status == 'invalid_quality') {
        state = state.copyWith(
          isAnalyzing: false,
          errorMessage: result.message,
          result: result,
          clearStep: true,
        );
        return result;
      }

      if (result.imageValid == null &&
          result.status == 'validation_service_error') {
        state = state.copyWith(
          isAnalyzing: false,
          errorMessage: result.message,
          result: result,
          clearStep: true,
        );
        return result;
      }

      state = state.copyWith(
        isAnalyzing: false,
        result: result,
        clearStep: true,
      );

      return result;
    } catch (e) {
      if (token != _analysisToken) return null;

      _cancelStageTimers();
      state = state.copyWith(
        isAnalyzing: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        clearStep: true,
      );
      return null;
    }
  }
}
