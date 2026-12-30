import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/harvest_calculation.dart';

class StorageService {
  Future<List<HarvestCalculation>> loadCalculations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.historyStorageKey);
    if (raw == null || raw.isEmpty) return <HarvestCalculation>[];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => HarvestCalculation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCalculations(List<HarvestCalculation> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(AppConstants.historyStorageKey, encoded);
  }

  Future<bool> loadUseMetric() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.preferredUnitKey) ?? true;
  }

  Future<void> saveUseMetric(bool useMetric) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.preferredUnitKey, useMetric);
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.themeModeKey, mode.name);
  }
}
