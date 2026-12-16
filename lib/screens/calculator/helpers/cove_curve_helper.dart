class CoveCurveHelper {
  static double parseNum(String? val) =>
      val == null ? 0.0 : (double.tryParse(val.trim().replaceAll(',', '.')) ?? 0.0);

  static double toFeet(double val, String unit) {
    switch (unit.toLowerCase()) {
      case 'cm':
        return val / 30.48;
      case 'meters':
      case 'meter':
      case 'm':
        return val * 3.28084;
      case 'inches':
      case 'inch':
      case 'in':
        return val / 12.0;
      case 'feet':
      case 'ft':
      default:
        return val;
    }
  }

  static double getSingleCurveSqft(String rText, String rUnit, String hText, String hUnit, String archType) {
    final r = parseNum(rText);
    final h = parseNum(hText);
    if (r <= 0 || h <= 0) return 4.36;
    final rInFeet = toFeet(r, rUnit);
    final hInFeet = toFeet(h, hUnit);
    double angleFactor = 3.1415926535 / 2.0;
    if (archType.contains('180')) {
      angleFactor = 3.1415926535;
    } else if (archType.contains('360')) {
      angleFactor = 2.0 * 3.1415926535;
    }
    return (angleFactor * rInFeet) * hInFeet;
  }
}
