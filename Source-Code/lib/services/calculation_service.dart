import '../core/app_constants.dart';
import '../models/harvest_calculation.dart';
import '../models/roof_material.dart';

abstract final class CalculationService {
  /// Calculates harvested rainwater volume in liters:
  /// 1 mm of rain over 1 m² = 1 liter before runoff loss.
  static double calculateHarvestedLiters({
    required double roofAreaSqM,
    required double rainfallMm,
    required double runoffCoefficient,
  }) {
    if (roofAreaSqM <= 0 || rainfallMm <= 0 || runoffCoefficient <= 0) {
      return 0;
    }
    return roofAreaSqM * rainfallMm * runoffCoefficient;
  }

  /// Recommends a practical storage tank size assuming ~10% of annual yield
  /// as an active buffer, rounded up to the nearest standard tank capacity.
  static double recommendTankLiters(double harvestedLiters) {
    if (harvestedLiters <= 0) return 0;
    final targetBuffer = harvestedLiters * 0.10;
    for (final size in AppConstants.standardTankSizesLiters) {
      if (size >= targetBuffer) return size;
    }
    return AppConstants.standardTankSizesLiters.last;
  }

  static HarvestCalculation buildCalculation({
    required String label,
    required double roofAreaSqM,
    required double rainfallMm,
    required RoofMaterial material,
    DateTime? createdAt,
  }) {
    final now = createdAt ?? DateTime.now();
    final harvested = calculateHarvestedLiters(
      roofAreaSqM: roofAreaSqM,
      rainfallMm: rainfallMm,
      runoffCoefficient: material.runoffCoefficient,
    );
    final tank = recommendTankLiters(harvested);
    return HarvestCalculation(
      id: now.microsecondsSinceEpoch.toString(),
      label: label.trim().isEmpty ? '${material.label} Roof' : label.trim(),
      roofAreaSqM: roofAreaSqM,
      rainfallMm: rainfallMm,
      roofMaterial: material.id,
      runoffCoefficient: material.runoffCoefficient,
      harvestedLiters: harvested,
      recommendedTankLiters: tank,
      createdAt: now,
    );
  }
}
