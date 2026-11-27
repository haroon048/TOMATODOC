import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/scan/providers/scan_provider.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/ai_service.dart';

class _DelayedAIService extends AIService {
  final Completer<PredictionResult> completer = Completer<PredictionResult>();
  bool cancelCalled = false;

  @override
  void cancelCurrentRequest() {
    cancelCalled = true;
    super.cancelCurrentRequest();
  }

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
  group('M3: tab switch / cancel stops the analysis result', () {
    test('cancelling mid-analysis drops the late result', () async {
      final service = _DelayedAIService();
      final notifier = ScanNotifier(service);
      notifier.selectSampleImage(Uint8List.fromList([1, 2, 3]), 'leaf.jpg');
      final future = notifier.analyzeImage('en');
      await Future<void>.delayed(Duration.zero);
      expect(notifier.state.isAnalyzing, isTrue);

      notifier.cancelAnalysis();
      expect(service.cancelCalled, isTrue);

      service.completer.complete(_validResult());
      expect(await future, isNull);
      expect(notifier.state.isAnalyzing, isFalse);
      expect(notifier.state.result, isNull);
      expect(notifier.state.errorMessage, isNull);
    });

    test('without cancel, a valid result still flows through', () async {
      final service = _DelayedAIService();
      final notifier = ScanNotifier(service);
      notifier.selectSampleImage(Uint8List.fromList([1, 2, 3]), 'leaf.jpg');
      final future = notifier.analyzeImage('en');
      await Future<void>.delayed(Duration.zero);
      service.completer.complete(_validResult());
      final result = await future;
      expect(result, isNotNull);
      expect(result!.prediction?.classIndex, 2);
      expect(notifier.state.isAnalyzing, isFalse);
      expect(notifier.state.result, isNotNull);
    });
  });
}
