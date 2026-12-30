class HarvestCalculation {
  const HarvestCalculation({
    required this.id,
    required this.label,
    required this.roofAreaSqM,
    required this.rainfallMm,
    required this.roofMaterial,
    required this.runoffCoefficient,
    required this.harvestedLiters,
    required this.recommendedTankLiters,
    required this.createdAt,
  });

  final String id;
  final String label;
  final double roofAreaSqM;
  final double rainfallMm;
  final String roofMaterial;
  final double runoffCoefficient;
  final double harvestedLiters;
  final double recommendedTankLiters;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'roofAreaSqM': roofAreaSqM,
        'rainfallMm': rainfallMm,
        'roofMaterial': roofMaterial,
        'runoffCoefficient': runoffCoefficient,
        'harvestedLiters': harvestedLiters,
        'recommendedTankLiters': recommendedTankLiters,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HarvestCalculation.fromJson(Map<String, dynamic> json) {
    return HarvestCalculation(
      id: json['id'] as String,
      label: (json['label'] as String?) ?? 'Roof Estimate',
      roofAreaSqM: (json['roofAreaSqM'] as num).toDouble(),
      rainfallMm: (json['rainfallMm'] as num).toDouble(),
      roofMaterial: json['roofMaterial'] as String,
      runoffCoefficient: (json['runoffCoefficient'] as num).toDouble(),
      harvestedLiters: (json['harvestedLiters'] as num).toDouble(),
      recommendedTankLiters: (json['recommendedTankLiters'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
