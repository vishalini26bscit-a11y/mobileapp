import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/harvest_calculation.dart';
import 'package:rainwater_calculator/models/roof_material.dart';
import 'package:rainwater_calculator/services/calculation_service.dart';
import 'package:rainwater_calculator/utils/unit_converter.dart';

void main() {
  group('CalculationService', () {
    test('calculates harvested liters accurately for metal roof', () {
      final liters = CalculationService.calculateHarvestedLiters(
        roofAreaSqM: 100,
        rainfallMm: 800,
        runoffCoefficient: RoofMaterial.metal.runoffCoefficient,
      );
      expect(liters, closeTo(72000, 0.001));
    });

    test('recommends standard tank size rounded up from 10% buffer', () {
      expect(CalculationService.recommendTankLiters(72000), 7500);
      expect(CalculationService.recommendTankLiters(0), 0);
    });

    test('buildCalculation populates JSON round-trip fields', () {
      final calc = CalculationService.buildCalculation(
        label: 'Main House',
        roofAreaSqM: 120,
        rainfallMm: 500,
        material: RoofMaterial.tile,
        createdAt: DateTime.utc(2026, 1, 15),
      );
      final decoded = HarvestCalculation.fromJson(calc.toJson());
      expect(decoded.label, 'Main House');
      expect(decoded.roofMaterial, 'tile');
      expect(decoded.harvestedLiters, closeTo(51000, 0.001));
      expect(decoded.recommendedTankLiters, 7500);
    });
  });

  group('UnitConverter', () {
    test('converts imperial to metric accurately', () {
      expect(UnitConverter.sqFtToSqM(1076.39104), closeTo(100, 0.01));
      expect(UnitConverter.inchesToMm(10), closeTo(254, 0.01));
      expect(UnitConverter.litersToGallons(100), closeTo(26.417, 0.01));
    });
  });
}
