import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_add_quotation_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_preview_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/cove_calculation_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_reset_helper.dart';
import 'package:pcm_wayanad/screens/calculator/units/calculator_unit_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Meter Cove uses native m2 without 10.764 for large and small rows', () {
    final ctrl = CalculatorController();
    ctrl.unit = 'Meter';
    ctrl.coveUnit = 'Meter';
    ctrl.hasCove = true;
    ctrl.coveLengthController.text = '3.80';
    ctrl.coveWidthController.text = '0.45';
    ctrl.coveQuantityController.text = '6';
    ctrl.coveLength2Controller.text = '3.45';
    ctrl.coveWidth2Controller.text = '0.45';
    ctrl.coveQuantity2Controller.text = '6';

    final lenSqft = CoveCalculationHelper.getLengthRowSqft(ctrl);
    final widSqft = CoveCalculationHelper.getWidthRowSqft(ctrl);
    expect(CoveCalculationHelper.getDisplayArea(CoveCalculationHelper.getLengthRowNative(ctrl), lenSqft, ctrl), closeTo(10.26, 0.0001));
    expect(CoveCalculationHelper.getDisplayArea(CoveCalculationHelper.getWidthRowNative(ctrl), widSqft, ctrl), closeTo(9.315, 0.0001));
    expect(CoveCalculationHelper.getTotalAreaInRoomUnit(ctrl), closeTo(19.575, 0.0001));

    ctrl.coveQuantityController.text = '2';
    final smallNative = CoveCalculationHelper.getLengthRowNative(ctrl);
    final smallSqft = CoveCalculationHelper.getLengthRowSqft(ctrl);
    expect(CoveCalculationHelper.getDisplayArea(smallNative, smallSqft, ctrl), closeTo(3.42, 0.0001));
  });

  test('COVE DESIGN TOTAL, THIS ENTRY TOTAL, and saved item match exact rounding', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Bedroom';
    ctrl.unit = 'Meter';
    ctrl.coveUnit = 'Meter';
    ctrl.hasCove = true;
    ctrl.coveLengthController.text = '3.80';
    ctrl.coveWidthController.text = '0.45';
    ctrl.coveQuantityController.text = '6';
    ctrl.coveLength2Controller.text = '3.45';
    ctrl.coveWidth2Controller.text = '0.45';
    ctrl.coveQuantity2Controller.text = '6';
    ctrl.coveRateController.text = '95';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    final coveTotal = CoveCalculationHelper.getCoveAmount(ctrl);
    expect(coveTotal, closeTo(20016.84, 0.5));
    expect(ctrl.coveRftController.text, '19.58');
    expect(ctrl.livePreviewAmount, closeTo(coveTotal, 0.001));

    final added = CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {});
    expect(added, isTrue);
    expect(ctrl.currentItems.length, 1);
    expect(ctrl.currentItems.first.amount, closeTo(coveTotal, 0.001));
  });

  test('Feet Cove calculation uses 10.7639104 divisor for m2 conversion without 3.2808 multiplier bug', () {
    final ctrl = CalculatorController();
    ctrl.unit = 'Feet';
    ctrl.coveUnit = 'Feet';
    ctrl.hasCove = true;
    ctrl.coveLengthController.text = '10.01';
    ctrl.coveWidthController.text = '0.98';
    ctrl.coveQuantityController.text = '6';
    ctrl.coveLength2Controller.text = '10.01';
    ctrl.coveWidth2Controller.text = '0.98';
    ctrl.coveQuantity2Controller.text = '6';
    ctrl.coveRateController.text = '100';

    final lenSqft = CoveCalculationHelper.getLengthRowSqft(ctrl);
    expect(lenSqft, closeTo(58.8588, 0.01));
    final sqMeterRow = lenSqft / 10.7639104;
    expect(sqMeterRow, closeTo(5.47, 0.01));

    final totalSqft = CoveCalculationHelper.getTotalCoveSqft(ctrl);
    expect(totalSqft, closeTo(117.72, 0.05));
    final totalSqM = totalSqft / 10.7639104;
    expect(totalSqM, closeTo(10.94, 0.01));

    final amount = CoveCalculationHelper.getCoveAmount(ctrl);
    expect(amount, closeTo(11771.76, 0.5));
  });

  test('Cove unit defaults to Meter and automatically syncs with active room unit', () {
    final ctrl = CalculatorController();
    expect(ctrl.coveUnit, 'Meter');

    CalculatorUnitHelper.handleUnitChange(ctrl, 'Feet');
    expect(ctrl.coveUnit, 'Feet');

    CalculatorUnitHelper.handleUnitChange(ctrl, 'CM');
    expect(ctrl.coveUnit, 'CM');

    CalculatorUnitHelper.handleUnitChange(ctrl, 'Meter');
    expect(ctrl.coveUnit, 'Meter');
  });

  test('Cove Light row inputs and exact Room # hydrate cleanly on edit reload', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Main Living Hall';
    ctrl.roomNumberController.text = '7';
    ctrl.unit = 'Meter';
    ctrl.coveUnit = 'Meter';
    ctrl.hasCove = true;
    ctrl.isCoveCeilingOn = true;
    ctrl.coveLengthController.text = '3.60';
    ctrl.coveWidthController.text = '0.45';
    ctrl.coveQuantityController.text = '1';
    ctrl.coveLength2Controller.text = '3.60';
    ctrl.coveWidth2Controller.text = '0.45';
    ctrl.coveQuantity2Controller.text = '1';
    ctrl.coveRateController.text = '95';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);

    final item = ctrl.currentItems.first;
    expect(item.roomNumber, '7');
    expect(item.sheetName, isNotNull);
    expect(item.sheetName!.contains('"cL":3.6'), isTrue);

    // Simulate edit reload
    final editCtrl = CalculatorController();
    CalculatorResetHelper.loadItemIntoControllers(editCtrl, item);
    expect(editCtrl.roomNumberController.text, '7');
    expect(editCtrl.coveLengthController.text, '3.6');
    expect(editCtrl.coveWidthController.text, '0.45');
    expect(editCtrl.coveLength2Controller.text, '3.6');
    expect(editCtrl.coveWidth2Controller.text, '0.45');
  });
}
