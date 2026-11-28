enum RiskLevel { low, medium, high }

class DiseaseRisk {
  final int classIndex;
  final RiskLevel level;
  final String date;
  final double temperatureC;
  final double humidity;
  final double precipitationMm;

  const DiseaseRisk({
    required this.classIndex,
    required this.level,
    required this.date,
    required this.temperatureC,
    required this.humidity,
    required this.precipitationMm,
  });
}
