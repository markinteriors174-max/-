import '../calculator_controller.dart';
import '../../../utils/pcm_math_engine.dart';
import 'cove_curve_helper.dart';

class CoveCalculationHelper {
  static const double _sqftPerSqm = 10.7639104;

  static double parseNum(String? val) => CoveCurveHelper.parseNum(val);

  static String effectiveUnit(CalculatorController ctrl) =>
      ctrl.coveUnit.isNotEmpty ? ctrl.coveUnit : ctrl.unit;

  static bool isMeterUnit(String unit) {
    final u = unit.trim().toLowerCase();
    return u == 'meters' || u == 'meter' || u == 'sqm' || u == 'm';
  }

  static double getConversionFactor(CalculatorController ctrl) =>
      PcmMathEngine.getUnitConversionFactor(effectiveUnit(ctrl));

  static double toFeet(double val, String unit) => CoveCurveHelper.toFeet(val, unit);

  static bool hasRowInputs(CalculatorController ctrl) =>
      parseNum(ctrl.coveLengthController.text) > 0 ||
      parseNum(ctrl.coveLength2Controller.text) > 0 ||
      ctrl.extraCoveRows.any((r) => parseNum(r.lengthController.text) > 0) ||
      ctrl.coveCurveSqft > 0;

  static double _rowNative(double l, String borderText, String qtyText, String coveUnit) {
    double b = parseNum(borderText);
    if (b <= 0) b = 1.0;
    final q = parseNum(qtyText);
    return l * b * (q == 0 ? 1.0 : q);
  }

  static double getLengthRowNative(CalculatorController ctrl) => _rowNative(
      parseNum(ctrl.coveLengthController.text), ctrl.coveWidthController.text, ctrl.coveQuantityController.text, effectiveUnit(ctrl));

  static double getWidthRowNative(CalculatorController ctrl) {
    final bText = ctrl.coveWidth2Controller.text.trim().isNotEmpty ? ctrl.coveWidth2Controller.text : ctrl.coveWidthController.text;
    return _rowNative(parseNum(ctrl.coveLength2Controller.text), bText, ctrl.coveQuantity2Controller.text, effectiveUnit(ctrl));
  }

  static double getExtraRowNative(CoveLightRow row, CalculatorController ctrl) =>
      _rowNative(parseNum(row.lengthController.text), row.widthController.text, row.quantityController.text, effectiveUnit(ctrl));

  static double getExtraRowsTotalNative(CalculatorController ctrl) =>
      ctrl.extraCoveRows.fold(0.0, (sum, r) => sum + getExtraRowNative(r, ctrl));

  static double getLengthRowSqft(CalculatorController ctrl) => getLengthRowNative(ctrl) * getConversionFactor(ctrl);
  static double getWidthRowSqft(CalculatorController ctrl) => getWidthRowNative(ctrl) * getConversionFactor(ctrl);
  static double getExtraRowSqft(CoveLightRow row, CalculatorController ctrl) => getExtraRowNative(row, ctrl) * getConversionFactor(ctrl);
  static double getExtraRowsTotalSqft(CalculatorController ctrl) => getExtraRowsTotalNative(ctrl) * getConversionFactor(ctrl);

  static double getTotalCoveNative(CalculatorController ctrl) =>
      getLengthRowNative(ctrl) + getWidthRowNative(ctrl) + getExtraRowsTotalNative(ctrl);

  static double getTotalCoveSqft(CalculatorController ctrl) =>
      (getTotalCoveNative(ctrl) * getConversionFactor(ctrl)) + ctrl.coveCurveSqft;

  static double getDisplayArea(double nativeArea, double areaSqft, CalculatorController ctrl) {
    if (!isMeterUnit(ctrl.unit)) return areaSqft;
    return isMeterUnit(effectiveUnit(ctrl)) ? nativeArea : (areaSqft / _sqftPerSqm);
  }

  static double getTotalAreaInRoomUnit(CalculatorController ctrl) {
    final native = getTotalCoveNative(ctrl);
    final sqft = getTotalCoveSqft(ctrl);
    if (!isMeterUnit(ctrl.unit)) return sqft;
    if (isMeterUnit(effectiveUnit(ctrl))) return native + (ctrl.coveCurveSqft / _sqftPerSqm);
    return sqft / _sqftPerSqm;
  }

  static double getSingleCurveSqft(String rText, String rUnit, String hText, String hUnit, String archType) =>
      CoveCurveHelper.getSingleCurveSqft(rText, rUnit, hText, hUnit, archType);

  static double getCustomRate(CalculatorController ctrl) {
    final val = parseNum(ctrl.coveRateController.text);
    if (val > 0) return val;
    final mainR = parseNum(ctrl.rateController.text);
    return mainR > 0 ? mainR : 105.0;
  }

  static double getCoveAmount(CalculatorController ctrl) =>
      PcmMathEngine.calculateAmount(areaSqFt: getTotalCoveSqft(ctrl), rate: getCustomRate(ctrl));
}
