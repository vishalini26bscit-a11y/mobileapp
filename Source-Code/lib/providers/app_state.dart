import 'package:material_ui/material_ui.dart';

import '../models/harvest_calculation.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;

  List<HarvestCalculation> _history = <HarvestCalculation>[];
  bool _useMetric = true;
  ThemeMode _themeMode = ThemeMode.system;
  bool _loaded = false;

  List<HarvestCalculation> get history => List.unmodifiable(_history);
  HarvestCalculation? get latest => _history.isEmpty ? null : _history.first;
  bool get useMetric => _useMetric;
  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    _history = await _storage.loadCalculations();
    _useMetric = await _storage.loadUseMetric();
    _themeMode = await _storage.loadThemeMode();
    _loaded = true;
    notifyListeners();
  }

  Future<void> addCalculation(HarvestCalculation item) async {
    _history = <HarvestCalculation>[item, ..._history];
    notifyListeners();
    await _storage.saveCalculations(_history);
  }

  Future<void> removeCalculation(String id) async {
    _history = _history.where((e) => e.id != id).toList();
    notifyListeners();
    await _storage.saveCalculations(_history);
  }

  Future<void> setUseMetric(bool value) async {
    if (_useMetric == value) return;
    _useMetric = value;
    notifyListeners();
    await _storage.saveUseMetric(value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }
}
