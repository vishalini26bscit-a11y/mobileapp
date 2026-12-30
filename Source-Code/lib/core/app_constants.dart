abstract final class AppConstants {
  static const String historyStorageKey = 'harvest_history_v1';
  static const String preferredUnitKey = 'preferred_unit_v1';
  static const String themeModeKey = 'theme_mode_v1';

  /// Standard practical storage tank capacities in liters.
  static const List<double> standardTankSizesLiters = <double>[
    500,
    1000,
    1500,
    2000,
    2500,
    5000,
    7500,
    10000,
    15000,
    20000,
    25000,
  ];
}
