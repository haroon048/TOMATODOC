import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/prediction_result.dart';
import '../../../services/ai_service.dart';
import '../../../services/camera/web_camera_helper.dart';
import '../widgets/invalid_tomato_dialog.dart';

final aiServiceProvider = Provider<AIService>((ref) => AIService());

class ScanState {
  final File? selectedImage;
  final Uint8List? imageBytes;
  final String? imageName;
  final bool isAnalyzing;
  final String? currentStep;
  final String? validationStatus; // "validating", "verified", "invalid", "error"
  final String? detectedSubject;
  final PredictionResult? result;
  final String? errorMessage;

  ScanState({
    this.selectedImage,
    this.imageBytes,
    this.imageName,
    this.isAnalyzing = false,
    this.currentStep,
    this.validationStatus,
    this.detectedSubject,
    this.result,
    this.errorMessage,
  });

  ScanState copyWith({
    File? selectedImage,
    Uint8List? imageBytes,
    String? imageName,
    bool? isAnalyzing,
    String? currentStep,
    String? validationStatus,
    String? detectedSubject,
    PredictionResult? result,
    String? errorMessage,
    bool clearImage = false,
    bool clearResult = false,
    bool clearError = false,
    bool clearStep = false,
    bool clearValidation = false,
  }) {
    return ScanState(
      selectedImage: clearImage ? null : (selectedImage ?? this.selectedImage),
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      imageName: clearImage ? null : (imageName ?? this.imageName),
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      currentStep: clearStep ? null : (currentStep ?? this.currentStep),
      validationStatus:
          clearValidation ? null : (validationStatus ?? this.validationStatus),
      detectedSubject: detectedSubject ?? this.detectedSubject,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ScanNotifier extends StateNotifier<ScanState> {
  final AIService _aiService;
  final ImagePicker _picker = ImagePicker();
  int _analysisToken = 0;

  ScanNotifier(this._aiService) : super(ScanState());

  Future<void> pickImage(ImageSource source, {BuildContext? context}) async {
    try {
      // 1. On Web with Camera source: use browser camera capture mechanism if supported
      if (kIsWeb && source == ImageSource.camera && isWebCameraSupported && context != null && context.mounted) {
        final bytes = await capturePhotoFromWeb(context);
        if (bytes != null) {
          state = state.copyWith(
            selectedImage: null,
            imageBytes: bytes,
            imageName: 'camera_photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
            validationStatus: null,
            detectedSubject: null,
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
          validationStatus: null,
          detectedSubject: null,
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
      validationStatus: null,
      detectedSubject: null,
      clearResult: true,
      clearError: true,
    );
  }

  void clearSelectedImage() {
    _analysisToken++;
    state = ScanState();
  }

  void cancelAnalysis() {
    _analysisToken++;
    state = state.copyWith(
      isAnalyzing: false,
      clearStep: true,
      clearValidation: true,
    );
  }

  Future<PredictionResult?> analyzeImage([String langCode = 'en']) async {
    if (state.selectedImage == null && state.imageBytes == null) return null;

    final token = ++_analysisToken;

    state = state.copyWith(
      isAnalyzing: true,
      validationStatus: 'validating',
      currentStep: 'Checking whether this image contains a tomato plant or tomato leaf...',
      clearError: true,
    );

    try {
      final result = await _aiService.predictDisease(
        imageFile: state.selectedImage,
        imageBytes: state.imageBytes,
        filename: state.imageName ?? 'leaf_image.jpg',
        langCode: langCode,
      );

      if (token != _analysisToken) return null;

      // Check validation outcome from the gateway
      if (result.imageValid == false || result.status == 'invalid_image' || result.status == 'invalid_quality') {
        state = state.copyWith(
          isAnalyzing: false,
          validationStatus: 'invalid',
          detectedSubject: result.detectedSubject,
          errorMessage: result.message,
          result: result,
        );
        return result;
      }

      if (result.imageValid == null && result.status == 'validation_service_error') {
        state = state.copyWith(
          isAnalyzing: false,
          validationStatus: 'service_error',
          errorMessage: result.message,
          result: result,
        );
        return result;
      }

      // Valid tomato leaf! Show transition confirmation
      state = state.copyWith(
        validationStatus: 'verified',
        currentStep: '✓ Image Verified — Tomato leaf detected. Starting disease analysis...',
        detectedSubject: result.detectedSubject,
      );
      await Future.delayed(const Duration(milliseconds: 500));

      if (token != _analysisToken) return null;

      state = state.copyWith(
        isAnalyzing: false,
        result: result,
      );

      return result;
    } catch (e) {
      if (token != _analysisToken) return null;

      state = state.copyWith(
        isAnalyzing: false,
        validationStatus: 'error',
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }
}

final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ScanNotifier(aiService);
});
