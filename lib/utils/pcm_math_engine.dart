class PcmMathEngine {
  static double getUnitConversionFactor(String unit) {
    final u = unit.trim().toLowerCase();
    if (u == 'meters' || u == 'meter' || u == 'sqm' || u == 'm' || u == 'rmt') {
      return 10.7639104;
    } else if (u == 'inches' || u == 'inch' || u == 'in' || u == 'sqin') {
      return 1.0 / 144.0;
    } else if (u == 'mm' || u == 'sq mm') {
      return 10.7639104 / 1000000.0;
    } else if (u == 'cm' || u == 'sq cm') {
      return 10.7639104 / 10000.0;
    }
    return 1.0;
  }

  static double calculateAreaSqFt({
    required double length,
    required double width,
    required double quantity,
    required String unit,
    bool isAreaUnit = true,
  }) {
    final factor = getUnitConversionFactor(unit);
    final q = quantity > 0 ? quantity : 1.0;
    if (isAreaUnit) {
      return length * width * q * factor;
    } else {
      return length * q * factor;
    }
  }

  static double calculateAmount({
    required double areaSqFt,
    required double rate,
  }) {
    final a = areaSqFt.isFinite ? areaSqFt : 0.0;
    final r = rate.isFinite ? rate : 0.0;
    return double.parse((a * r).toStringAsFixed(2));
  }

  static double calculatePlainAreaSqFt({
    required double length,
    required double width,
    required double quantity,
    required String unit,
    bool isAreaUnit = true,
    double extraSum = 0.0,
  }) {
    final base = calculateAreaSqFt(
      length: length,
      width: width,
      quantity: quantity,
      unit: unit,
      isAreaUnit: isAreaUnit,
    );
    return base + extraSum;
  }

  static double calculateCoveAreaSqFt({
    required double rft,
    required double quantity,
    required String unit,
  }) {
    final factor = getUnitConversionFactor(unit);
    final q = quantity > 0 ? quantity : 1.0;
    return rft * q * factor;
  }

  static double calculateSquareCenterAreaSqFt({
    required double length,
    required double width,
    required double quantity,
    required String unit,
  }) {
    return calculateAreaSqFt(
      length: length,
      width: width,
      quantity: quantity,
      unit: unit,
      isAreaUnit: true,
    );
  }

  static double calculateRoundCenterAreaSqFt({
    required double radius,
    required double deductionRadius,
    required String unit,
    double extraRowsSum = 0.0,
  }) {
    final u = unit.trim().toLowerCase();
    double rInMeters = radius;
    double dInMeters = deductionRadius;
    if (u == 'cm') {
      rInMeters = radius / 100.0;
      dInMeters = deductionRadius / 100.0;
    } else if (u == 'mm') {
      rInMeters = radius / 1000.0;
      dInMeters = deductionRadius / 1000.0;
    } else if (u == 'feet' || u == 'ft' || u == 'sqft') {
      rInMeters = radius / 3.28084;
      dInMeters = deductionRadius / 3.28084;
    } else if (u.contains('inch')) {
      rInMeters = radius * 0.0254;
      dInMeters = deductionRadius * 0.0254;
    }

    final fullCircleM2 = 3.1415926535 * rInMeters * rInMeters;
    final deductionM2 = 3.1415926535 * dInMeters * dInMeters;
    final netM2 = dInMeters > 0 ? (fullCircleM2 - deductionM2) : fullCircleM2;
    final netSqFt = netM2 * 10.7639104;
    return (radius > 0 ? netSqFt : 0.0) + extraRowsSum;
  }
}
