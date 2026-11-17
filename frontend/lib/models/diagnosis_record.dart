import 'prediction_result.dart';

class DiagnosisRecord {
  final String id;
  final String imagePath;
  final String diseaseName;
  final double confidence;
  final String severity;
  final DateTime timestamp;
  final PredictionDetail predictionDetail;
  final List<TopPredictionItem> topPredictions;

  DiagnosisRecord({
    required this.id,
    required this.imagePath,
    required this.diseaseName,
    required this.confidence,
    required this.severity,
    required this.timestamp,
    required this.predictionDetail,
    required this.topPredictions,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'diseaseName': diseaseName,
        'confidence': confidence,
        'severity': severity,
        'timestamp': timestamp.toIso8601String(),
        'predictionDetail': predictionDetail.toJson(),
        'topPredictions': topPredictions.map((e) => e.toJson()).toList(),
      };

  factory DiagnosisRecord.fromJson(Map<String, dynamic> json) => DiagnosisRecord(
        id: json['id'] ?? '',
        imagePath: json['imagePath'] ?? '',
        diseaseName: json['diseaseName'] ?? '',
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
        severity: json['severity'] ?? 'Medium',
        timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
        predictionDetail: PredictionDetail.fromJson(json['predictionDetail'] ?? {}),
        topPredictions: (json['topPredictions'] as List<dynamic>?)
                ?.map((e) => TopPredictionItem.fromJson(e))
                .toList() ??
            [],
      );
}
