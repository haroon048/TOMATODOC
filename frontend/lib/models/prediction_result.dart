import '../core/data/disease_repository.dart';

class TopPredictionItem {
  final String name;
  final int classIndex;
  final double confidence;

  TopPredictionItem({
    required this.name,
    required this.classIndex,
    required this.confidence,
  });

  factory TopPredictionItem.fromJson(Map<String, dynamic> json, [String langCode = 'en']) {
    final classIdx = json['class_index'] as int? ?? -1;
    final conf = (json['confidence'] as num?)?.toDouble() ?? 0.0;
    String dispName = json['name'] as String? ?? '';

    if (classIdx >= 0) {
      final disease = DiseaseRepository.getDisease(classIdx, langCode);
      dispName = disease.displayName;
    }

    return TopPredictionItem(
      name: dispName.isNotEmpty ? dispName : 'Unknown',
      classIndex: classIdx,
      confidence: conf,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'class_index': classIndex,
        'confidence': confidence,
      };
}

class PredictionDetail {
  final String name;
  final double confidence;
  final String confidenceStatus;
  final String confidenceMessage;
  final int classIndex;
  final String severity;
  final String description;
  final List<String> symptoms;
  final List<String> recommendations;
  final List<String> prevention;
  final String chemicalTreatment;
  final String organicTreatment;
  final String dosageInstructions;
  final List<String> safetyPrecautions;

  PredictionDetail({
    required this.name,
    required this.confidence,
    required this.confidenceStatus,
    required this.confidenceMessage,
    required this.classIndex,
    required this.severity,
    required this.description,
    required this.symptoms,
    required this.recommendations,
    required this.prevention,
    this.chemicalTreatment = '',
    this.organicTreatment = '',
    this.dosageInstructions = '',
    this.safetyPrecautions = const [],
  });

  factory PredictionDetail.fromClassIndex({
    required int classIndex,
    required double confidence,
    required String langCode,
    String? confidenceStatus,
    String? confidenceMessage,
  }) {
    final disease = DiseaseRepository.getDisease(classIndex, langCode);

    String status = confidenceStatus ?? '';
    String message = confidenceMessage ?? '';
    if (status.isEmpty || message.isEmpty) {
      status = 'Low';
      message =
          'The AI model has low confidence. Please upload a clearer image or inspect the plant again.';
      if (confidence >= 85) {
        status = 'High';
        message = 'The AI model is highly confident in this prediction.';
      } else if (confidence >= 60) {
        status = 'Medium';
        message =
            'The prediction is reasonably confident, but visual confirmation is recommended.';
      }
    }

    return PredictionDetail(
      name: disease.displayName,
      confidence: confidence,
      confidenceStatus: status,
      confidenceMessage: message,
      classIndex: classIndex,
      severity: disease.severity,
      description: disease.description,
      symptoms: disease.symptoms,
      recommendations: disease.recommendations,
      prevention: disease.prevention,
      chemicalTreatment: disease.chemicalTreatment,
      organicTreatment: disease.organicTreatment,
      dosageInstructions: disease.dosageInstructions,
      safetyPrecautions: disease.safetyPrecautions,
    );
  }

  factory PredictionDetail.fromJson(Map<String, dynamic> json, [String langCode = 'en']) {
    final classIdx = json['class_index'] as int? ?? -1;
    final conf = (json['confidence'] as num?)?.toDouble() ?? 0.0;

    if (classIdx >= 0) {
      return PredictionDetail.fromClassIndex(
        classIndex: classIdx,
        confidence: conf,
        langCode: langCode,
        confidenceStatus: json['confidence_status'] as String?,
        confidenceMessage: json['confidence_message'] as String?,
      );
    }

    return PredictionDetail(
      name: json['name'] ?? 'Unknown Disease',
      confidence: conf,
      confidenceStatus: json['confidence_status'] ?? 'Low',
      confidenceMessage: json['confidence_message'] ?? '',
      classIndex: classIdx,
      severity: json['severity'] ?? 'Medium',
      description: json['description'] ?? '',
      symptoms: (json['symptoms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      recommendations: (json['recommendations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      prevention: (json['prevention'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      chemicalTreatment: json['chemical_treatment'] ?? '',
      organicTreatment: json['organic_treatment'] ?? '',
      dosageInstructions: json['dosage_instructions'] ?? '',
      safetyPrecautions: (json['safety_precautions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'confidence': confidence,
        'confidence_status': confidenceStatus,
        'confidence_message': confidenceMessage,
        'class_index': classIndex,
        'severity': severity,
        'description': description,
        'symptoms': symptoms,
        'recommendations': recommendations,
        'prevention': prevention,
        'chemical_treatment': chemicalTreatment,
        'organic_treatment': organicTreatment,
        'dosage_instructions': dosageInstructions,
        'safety_precautions': safetyPrecautions,
      };
}

class PredictionResult {
  final bool success;
  final bool? imageValid; // true, false, or null (service error)
  final String status; // "valid_image", "invalid_image", "validation_service_error"
  final String message;
  final String? detectedSubject;
  final String filename;
  final PredictionDetail? prediction;
  final List<TopPredictionItem> topPredictions;

  PredictionResult({
    required this.success,
    this.imageValid,
    this.status = 'valid_image',
    this.message = '',
    this.detectedSubject,
    required this.filename,
    this.prediction,
    this.topPredictions = const [],
  });

  bool get isTomatoValid => imageValid == true;

  factory PredictionResult.fromJson(Map<String, dynamic> json, [String langCode = 'en']) {
    final success = json['success'] as bool? ?? true;
    final imageValid = json['image_valid'] as bool?;
    final status = json['status'] as String? ?? (imageValid == false ? 'invalid_image' : 'valid_image');
    final message = json['message'] as String? ?? '';
    final detectedSubject = json['detected_subject'] as String?;
    final filename = json['filename'] as String? ?? 'tomato_leaf.jpg';

    // If image is invalid or error, prediction will be null
    PredictionDetail? detail;
    final rawPred = json['prediction'];

    if (rawPred is Map<String, dynamic>) {
      final primaryClassIdx = rawPred['class_index'] as int? ?? -1;
      final primaryConf = (rawPred['confidence'] as num?)?.toDouble() ?? 0.0;

      if (primaryClassIdx >= 0) {
        detail = PredictionDetail.fromClassIndex(
          classIndex: primaryClassIdx,
          confidence: primaryConf,
          langCode: langCode,
          confidenceStatus: rawPred['confidence_status'] as String?,
          confidenceMessage: rawPred['confidence_message'] as String?,
        );
      } else {
        detail = PredictionDetail.fromJson(rawPred, langCode);
      }
    } else if (json.containsKey('class_index')) {
      final primaryClassIdx = json['class_index'] as int?;
      if (primaryClassIdx != null) {
        final primaryConf = (json['confidence'] as num?)?.toDouble() ?? 0.0;
        detail = PredictionDetail.fromClassIndex(
          classIndex: primaryClassIdx,
          confidence: primaryConf,
          langCode: langCode,
          confidenceStatus: json['confidence_status'] as String?,
          confidenceMessage: json['confidence_message'] as String?,
        );
      }
    }

    final rawTopList = (json['top_predictions'] as List<dynamic>?) ?? [];
    final List<TopPredictionItem> topItems = [];

    for (final rawItem in rawTopList) {
      if (rawItem is Map<String, dynamic>) {
        topItems.add(TopPredictionItem.fromJson(rawItem, langCode));
      }
    }

    return PredictionResult(
      success: success,
      imageValid: imageValid,
      status: status,
      message: message,
      detectedSubject: detectedSubject,
      filename: filename,
      prediction: detail,
      topPredictions: topItems,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'image_valid': imageValid,
        'status': status,
        'message': message,
        'detected_subject': detectedSubject,
        'filename': filename,
        'prediction': prediction?.toJson(),
        'top_predictions': topPredictions.map((e) => e.toJson()).toList(),
      };
}
