class WeatherRiskSummary {
  final List<int> highRiskClassIndices;
  final String date;
  final double? latitude;
  final double? longitude;

  const WeatherRiskSummary({
    required this.highRiskClassIndices,
    required this.date,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'highRiskClassIndices': highRiskClassIndices,
      'date': date,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory WeatherRiskSummary.fromJson(Map<String, dynamic> json) {
    final indices = json['highRiskClassIndices'];
    return WeatherRiskSummary(
      highRiskClassIndices: indices is List
          ? indices.whereType<num>().map((n) => n.toInt()).toList()
          : const [],
      date: json['date']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
