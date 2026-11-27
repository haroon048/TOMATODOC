import '../../../core/data/disease_repository.dart';

class AssistantDisease {
  final String name;
  final String severity;
  final String description;
  final List<String> recommendations;
  final int classIndex;

  const AssistantDisease({
    required this.name,
    required this.severity,
    required this.description,
    required this.recommendations,
    this.classIndex = -1,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'severity': severity,
      'description': description,
      'recommendations': recommendations,
      'class_index': classIndex,
    };
  }

  factory AssistantDisease.fromJson(Map<String, dynamic> json) {
    final recs = json['recommendations'];
    final name = json['name'] as String? ?? '';
    final storedIndex = json['class_index'] as int?;
    return AssistantDisease(
      name: name,
      severity: json['severity'] as String? ?? '',
      description: json['description'] as String? ?? '',
      recommendations:
          recs is List ? recs.map((e) => e.toString()).toList() : <String>[],
      classIndex:
          storedIndex ?? DiseaseRepository.classIndexForDisplayName(name),
    );
  }
}
