import 'diagnosis_record.dart';

enum PlantProgress { improved, worsened, same }

class Plant {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> scanIds;

  Plant({
    required this.id,
    required this.name,
    required this.createdAt,
    DateTime? updatedAt,
    this.scanIds = const [],
  }) : updatedAt = updatedAt ?? createdAt;

  Plant copyWith({String? name, List<String>? scanIds, DateTime? updatedAt}) =>
      Plant(
        id: id,
        name: name ?? this.name,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        scanIds: scanIds ?? this.scanIds,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'scanIds': scanIds,
      };

  factory Plant.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now();
    return Plant(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      createdAt: createdAt,
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? createdAt,
      scanIds: (json['scanIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  static List<DiagnosisRecord> linkedRecords(
    Plant plant,
    List<DiagnosisRecord> all,
  ) {
    final ids = plant.scanIds.toSet();
    final linked = all.where((record) => ids.contains(record.id)).toList();
    linked.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return linked;
  }

  static bool isHealthyRecord(DiagnosisRecord record) {
    if (record.predictionDetail.classIndex == 2) return true;
    return record.diseaseName.trim().toLowerCase() == 'healthy';
  }

  static PlantProgress progressFor(List<DiagnosisRecord> records) {
    if (records.length < 2) return PlantProgress.same;
    final sorted = [...records]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final latest = sorted.first;
    final earlier = sorted.sublist(1);
    if (isHealthyRecord(latest)) {
      return earlier.any((record) => !isHealthyRecord(record))
          ? PlantProgress.improved
          : PlantProgress.same;
    }
    if (earlier.any(isHealthyRecord)) return PlantProgress.worsened;
    final sameDisease = earlier.where((record) {
      if (latest.predictionDetail.classIndex >= 0 &&
          record.predictionDetail.classIndex >= 0) {
        return record.predictionDetail.classIndex ==
            latest.predictionDetail.classIndex;
      }
      return record.diseaseName.toLowerCase() ==
          latest.diseaseName.toLowerCase();
    }).toList();
    if (sameDisease.isEmpty) return PlantProgress.same;
    final previous = sameDisease.first;
    if (latest.confidence < previous.confidence) {
      return PlantProgress.improved;
    }
    if (latest.confidence > previous.confidence) {
      return PlantProgress.worsened;
    }
    return PlantProgress.same;
  }
}
