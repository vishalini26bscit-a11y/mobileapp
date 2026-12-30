import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/roof_material.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/services/calculation_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('AppState persists calculations and preferences via SharedPreferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final state = AppState();
    await state.load();
    expect(state.isLoaded, isTrue);
    expect(state.history, isEmpty);

    final calc = CalculationService.buildCalculation(
      label: 'Garage Roof',
      roofAreaSqM: 50,
      rainfallMm: 600,
      material: RoofMaterial.concrete,
    );

    await state.addCalculation(calc);
    await state.setUseMetric(false);
    await state.setThemeMode(ThemeMode.dark);

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.history.length, 1);
    expect(reloaded.history.first.label, 'Garage Roof');
    expect(reloaded.useMetric, isFalse);
    expect(reloaded.themeMode, ThemeMode.dark);

    await reloaded.removeCalculation(calc.id);
    expect(reloaded.history, isEmpty);
  });
}
