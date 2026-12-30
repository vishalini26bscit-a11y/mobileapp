abstract final class UnitConverter {
  static const double _sqFtPerSqM = 10.7639104;
  static const double _mmPerInch = 25.4;
  static const double _gallonsPerLiter = 0.264172052;

  static double sqFtToSqM(double sqFt) => sqFt / _sqFtPerSqM;
  static double sqMToSqFt(double sqM) => sqM * _sqFtPerSqM;

  static double inchesToMm(double inches) => inches * _mmPerInch;
  static double mmToInches(double mm) => mm / _mmPerInch;

  static double litersToGallons(double liters) => liters * _gallonsPerLiter;

  static String formatVolume(double liters, {required bool metric}) {
    if (metric) {
      if (liters >= 1000) {
        return '${(liters / 1000).toStringAsFixed(2)} kL (${liters.round()} L)';
      }
      return '${liters.round()} L';
    }
    final gallons = litersToGallons(liters);
    return '${gallons.round()} gal';
  }
}
