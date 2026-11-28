import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/scan/providers/scan_provider.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/ai_service.dart';

class _HangingAIService extends AIService {
  final Completer<PredictionResult> completer = Completer<PredictionResult>();

  @override
  Future<PredictionResult> predictDisease({
    File? imageFile,
    Uint8List? imageBytes,
    String filename = 'leaf_image.jpg',
    String langCode = 'en',
  }) {
    return completer.future;
  }
}

PredictionResult _validResult() {
  return PredictionResult(
    success: true,
    imageValid: true,
    status: 'valid_image',
    filename: 'leaf.jpg',
    prediction: PredictionDetail(
      name: 'Healthy',
      confidence: 0.9,
      confidenceStatus: 'High',
      confidenceMessage: 'The AI model is highly confident in this prediction.',
      classIndex: 2,
      severity: 'None',
      description: 'Healthy leaf.',
      symptoms: const [],
      recommendations: const [],
      prevention: const [],
    ),
  );
}

void main() {
  group('Analysis staged progress', () {
    test('step advances while waiting and clears on result', () async {
      final service = _HangingAIService();
      final notifier = ScanNotifier(
        service,
        stage2After: const Duration(milliseconds: 30),
        stage3After: const Duration(milliseconds: 150),
      );
      addTearDown(notifier.dispose);

      notifier.selectSampleImage(Uint8List.fromList([1, 2, 3]), 'leaf.jpg');
      final future = notifier.analyzeImage('en');
      expect(notifier.state.isAnalyzing, isTrue);
      expect(notifier.state.currentStep, 'analysis_step_checking');

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(notifier.state.currentStep, 'analysis_step_analyzing');

      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(notifier.state.currentStep, 'analysis_step_waiting');

      service.completer.complete(_validResult());
      final result = await future;
      expect(result, isNotNull);
      expect(notifier.state.isAnalyzing, isFalse);
      expect(notifier.state.result, isNotNull);
      expect(notifier.state.currentStep, isNull);
    });

    test('cancelling stops the stage timers', () async {
      final service = _HangingAIService();
      final notifier = ScanNotifier(
        service,
        stage2After: const Duration(milliseconds: 30),
        stage3After: const Duration(milliseconds: 60),
      );
      addTearDown(notifier.dispose);

      notifier.selectSampleImage(Uint8List.fromList([1, 2, 3]), 'leaf.jpg');
      final future = notifier.analyzeImage('en');
      notifier.cancelAnalysis();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(notifier.state.currentStep, isNull);
      service.completer.complete(_validResult());
      expect(await future, isNull);
    });
  });
}
