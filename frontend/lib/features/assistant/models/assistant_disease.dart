class AssistantDisease {
  final String name;
  final String severity;
  final String description;
  final List<String> recommendations;

  const AssistantDisease({
    required this.name,
    required this.severity,
    required this.description,
    required this.recommendations,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'severity': severity,
      'description': description,
      'recommendations': recommendations,
    };
  }

  factory AssistantDisease.fromJson(Map<String, dynamic> json) {
    final recs = json['recommendations'];
    return AssistantDisease(
      name: json['name'] as String? ?? '',
      severity: json['severity'] as String? ?? '',
      description: json['description'] as String? ?? '',
      recommendations:
          recs is List ? recs.map((e) => e.toString()).toList() : <String>[],
    );
  }
}
