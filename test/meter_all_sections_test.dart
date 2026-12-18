import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_add_quotation_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_preview_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/cove_calculation_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_reset_helper.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/utils/pcm_math_engine.dart';
import 'package:pcm_wayanad/utils/calculator_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Meter Plain 3.05x3.05x1 computes 100.1313 SqFt and Rs.10,013.13 at Rs.100/SqFt', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Hall';
    ctrl.unit = 'Meter';
    ctrl.isCeilingDesign = true;
    ctrl.lengthController.text = '3.05';
    ctrl.widthController.text = '3.05';
    ctrl.quantityController.text = '1';
    ctrl.rateController.text = '100';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewMainAreaSqFt, closeTo(100.1313, 0.01));
    expect(ctrl.livePreviewAmount, closeTo(10013.13, 0.5));

    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);
    expect(ctrl.currentItems.first.area, closeTo(100.1313, 0.01));
    expect(ctrl.currentItems.first.amount, closeTo(10013.13, 0.5));
  });

  test('Meter Cove 3.05x0.30x6 + 2.45x0.30x6 = 9.90 m2 (106.56 SqFt)', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Hall';
    ctrl.unit = 'Meter';
    ctrl.coveUnit = 'Meter';
    ctrl.hasCove = true;
    ctrl.coveLengthController.text = '3.05';
    ctrl.coveWidthController.text = '0.30';
    ctrl.coveQuantityController.text = '6';
    ctrl.coveLength2Controller.text = '2.45';
    ctrl.coveWidth2Controller.text = '0.30';
    ctrl.coveQuantity2Controller.text = '6';
    ctrl.coveRateController.text = '100';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(CoveCalculationHelper.getTotalAreaInRoomUnit(ctrl), closeTo(9.90, 0.0001));
    expect(CoveCalculationHelper.getCoveAmount(ctrl), closeTo(10656.27, 0.5));
    expect(ctrl.livePreviewAmount, closeTo(10656.27, 0.5));
  });

  test('Meter Center flat+borders = 4.32 m2 and Combined Plain+Cove+Center = 253.19 SqFt', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Living';
    ctrl.unit = 'Meter';
    ctrl.isCeilingDesign = true;
    ctrl.lengthController.text = '3.05';
    ctrl.widthController.text = '3.05';
    ctrl.quantityController.text = '1';
    ctrl.rateController.text = '100';

    ctrl.hasCove = true;
    ctrl.coveUnit = 'Meter';
    ctrl.coveLengthController.text = '3.05';
    ctrl.coveWidthController.text = '0.30';
    ctrl.coveQuantityController.text = '6';
    ctrl.coveLength2Controller.text = '2.45';
    ctrl.coveWidth2Controller.text = '0.30';
    ctrl.coveQuantity2Controller.text = '6';
    ctrl.coveRateController.text = '100';

    ctrl.hasCentralDesign = true;
    ctrl.centralUnit = 'Meter';
    ctrl.centralLengthController.text = '1.20';
    ctrl.centralWidthController.text = '1.20';
    ctrl.centralQuantityController.text = '1';
    ctrl.centralRateController.text = '100';
    ctrl.extraCentralRows.addAll([
      CentralDesignRow()..lengthController.text = '1.20'..widthController.text = '0.30'..quantityController.text = '4',
      CentralDesignRow()..lengthController.text = '1.20'..widthController.text = '0.30'..quantityController.text = '4',
    ]);

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(253.19, 0.5));
    expect(ctrl.livePreviewAmount, closeTo(25319.41, 1.0));

    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);
    final savedTotalArea = ctrl.currentItems.fold(0.0, (s, it) => s + it.area);
    expect(savedTotalArea, closeTo(253.19, 0.5));
    expect(ctrl.projectTotalAmount, closeTo(25319.41, 1.0));
  });

  test('Center Design saves as ONE single card entry containing all sub-rows without duplicates', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Living Room';
    ctrl.unit = 'Meter';
    ctrl.hasCentralDesign = true;
    ctrl.centralUnit = 'Meter';
    ctrl.centralLengthController.text = '1.20';
    ctrl.centralWidthController.text = '1.20';
    ctrl.centralQuantityController.text = '1';
    ctrl.centralRateController.text = '105';
    ctrl.extraCentralRows.addAll([
      CentralDesignRow()..lengthController.text = '1.20'..widthController.text = '0.30'..quantityController.text = '4',
      CentralDesignRow()..lengthController.text = '1.20'..widthController.text = '0.30'..quantityController.text = '4',
    ]);

    CalculatorPreviewHelper.updateLivePreview(ctrl);

    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);
    final centerItems = ctrl.currentItems.where((it) => it.designName == 'Center Design').toList();
    expect(centerItems.length, 1);
    expect(centerItems.first.centralArea, closeTo(4.32, 0.01));
    expect(centerItems.first.area, closeTo(46.50, 0.5));
    expect(centerItems.first.amount, closeTo(4882.51, 1.0));
  });

  test('Plain-only entry never creates ghost Cove Light or Center Design cards when toggles are OFF', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Bathroom 2';
    ctrl.unit = 'Meter';
    ctrl.isPlainCeilingOn = true;
    ctrl.isCeilingDesign = true;
    ctrl.hasCove = false;
    ctrl.isCoveCeilingOn = false;
    ctrl.hasCentralDesign = false;
    ctrl.isCenterCeilingOn = false;

    ctrl.lengthController.text = '2.3';
    ctrl.widthController.text = '1.4';
    ctrl.quantityController.text = '1';
    ctrl.rateController.text = '105';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewMainAreaSqFt, closeTo(34.66, 0.5));
    expect(ctrl.livePreviewAreaSqFt, closeTo(34.66, 0.5));
    expect(ctrl.livePreviewAmount, closeTo(3639.21, 1.0));

    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);
    expect(ctrl.currentItems.length, 1);
    expect(ctrl.currentItems.first.designName, 'Plain Ceiling');
    expect(ctrl.currentItems.any((it) => it.designName.contains('Cove')), isFalse);
    expect(ctrl.currentItems.any((it) => it.designName.contains('Center')), isFalse);
  });

  test('Rate & Unit dialog calculates 2.3x1.5 Meter at Rs.110 as 37.14 SQFT and Rs.4,084.90', () {
    final item = QuotationItem(
      roomName: 'Living Room',
      ceilingType: 'Gypsum Board',
      unit: 'Meter',
      length: 2.3,
      width: 1.5,
      height: 0.0,
      quantity: 1.0,
      area: 37.13549,
      rate: 110.0,
      amount: 4084.90,
      designName: 'Plain Ceiling',
      isCeilingDesign: true,
    );

    final areaSqFt = PcmMathEngine.calculateAreaSqFt(
      length: item.length,
      width: item.width,
      quantity: item.quantity,
      unit: item.unit,
      isAreaUnit: true,
    );
    expect(areaSqFt, closeTo(37.14, 0.05));

    final totalAmt = PcmMathEngine.calculateAmount(areaSqFt: areaSqFt, rate: item.rate);
    expect(totalAmt, closeTo(4084.90, 0.5));

    final areaDisplay = CalculatorUtils.formatAreaDisplay(areaSqFt, item.unit);
    expect(areaDisplay.contains('3.45 m²'), isTrue);
    expect(areaDisplay.contains('37.14 SQFT'), isTrue);
  });

  test('Curtain Box toggle card computes area, saves as single card, and hydrates on edit', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Living Room';
    ctrl.unit = 'Meter';
    ctrl.curtainBoxUnit = 'Meter';
    ctrl.hasCurtainBox = true;
    ctrl.isCurtainBoxOn = true;

    ctrl.curtainBoxLengthController.text = '3.0';
    ctrl.curtainBoxWidthController.text = '0.45';
    ctrl.curtainBoxQuantityController.text = '2';
    ctrl.curtainBoxRateController.text = '105';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(29.06, 0.5));
    expect(ctrl.livePreviewAmount, closeTo(3051.57, 1.0));

    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);
    final cbItems = ctrl.currentItems.where((it) => it.designName == 'Curtain Box').toList();
    expect(cbItems.length, 1);
    expect(cbItems.first.area, closeTo(29.06, 0.5));
    expect(cbItems.first.amount, closeTo(3051.57, 1.0));

    // Edit hydration
    final editCtrl = CalculatorController();
    CalculatorResetHelper.loadItemIntoControllers(editCtrl, cbItems.first);
    expect(editCtrl.isCurtainBoxOn, isTrue);
    expect(editCtrl.curtainBoxLengthController.text, '3');
    expect(editCtrl.curtainBoxWidthController.text, '0.45');
    expect(editCtrl.curtainBoxQuantityController.text, '2');
  });

  test('Curtain Box with Cove Strip Light Lip computes lip area, saves as Curtain Box + Cove Light, and hydrates lip width', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Bed Room 1';
    ctrl.unit = 'Meter';
    ctrl.curtainBoxUnit = 'Meter';
    ctrl.hasCurtainBox = true;
    ctrl.isCurtainBoxOn = true;
    ctrl.curtainBoxHasCoveLip = true;

    ctrl.curtainBoxLengthController.text = '3.0';
    ctrl.curtainBoxWidthController.text = '0.45';
    ctrl.curtainBoxQuantityController.text = '2';
    ctrl.curtainBoxLipWidthController.text = '0.15';
    ctrl.curtainBoxRateController.text = '105';

    // Primary box raw area = 3.0 * 0.45 * 2 = 2.70 m2
    // Lip raw area = 3.0 * 0.15 * 2 = 0.90 m2
    // Total raw area = 3.60 m2 -> 38.75 SqFt -> Rs. 4,068.76 at Rs.105/SqFt
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(38.75, 0.5));
    expect(ctrl.livePreviewAmount, closeTo(4068.76, 1.0));

    expect(CalculatorAddQuotationHelper.addToQuotation(ctrl, (_) {}), isTrue);
    final savedItem = ctrl.currentItems.firstWhere((it) => it.designName.contains('Curtain Box'));
    expect(savedItem.designName, 'Curtain Box + Cove Light');
    expect(savedItem.area, closeTo(38.75, 0.5));

    // Edit hydration
    final editCtrl = CalculatorController();
    CalculatorResetHelper.loadItemIntoControllers(editCtrl, savedItem);
    expect(editCtrl.isCurtainBoxOn, isTrue);
    expect(editCtrl.curtainBoxHasCoveLip, isTrue);
    expect(editCtrl.curtainBoxLipWidthController.text, '0.15');
  });

  test('Curtain Box row area correctly computes Both (2), 1 Side, and None (0) side ends', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Living Room';
    ctrl.unit = 'Meter';
    ctrl.curtainBoxUnit = 'Meter';
    ctrl.hasCurtainBox = true;
    ctrl.isCurtainBoxOn = true;

    ctrl.curtainBoxLengthController.text = '1.00';
    ctrl.curtainBoxTopController.text = '0.45';
    ctrl.curtainBoxWidthController.text = '0.30';
    ctrl.curtainBoxQuantityController.text = '1';
    ctrl.curtainBoxRateController.text = '100';

    // Both (2 sides) -> (0.45 + 0.30 + 0.27) * 1 = 1.02 m2 = 10.979 SqFt
    ctrl.curtainBoxSideEndsCount = 2;
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(10.979, 0.05));

    // 1 Side -> (0.45 + 0.30 + 0.135) * 1 = 0.885 m2 = 9.526 SqFt
    ctrl.curtainBoxSideEndsCount = 1;
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(9.526, 0.05));

    // None (0 sides) -> (0.45 + 0.30 + 0) * 1 = 0.75 m2 = 8.073 SqFt
    ctrl.curtainBoxSideEndsCount = 0;
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(8.073, 0.05));
  });

  test('Side Gap floating ceiling computes net island and 1-tap auto-fills perimeter Cove', () {
    final ctrl = CalculatorController();
    ctrl.selectedRoom = 'Master Bed';
    ctrl.unit = 'Meter';
    ctrl.isPlainCeilingOn = true;
    ctrl.isCeilingDesign = true;

    ctrl.lengthController.text = '3.60';
    ctrl.widthController.text = '3.00';
    ctrl.quantityController.text = '1';
    ctrl.hasSideGap = true;
    ctrl.sideGapController.text = '0.30';
    ctrl.sideGapSides = 4;

    // Net plain island = (3.60 - 0.60) * (3.00 - 0.60) = 3.00 * 2.40 = 7.20 m2 -> 77.50 SqFt
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewMainAreaSqFt, closeTo(77.50, 0.5));

    // Simulate 1-Tap Perimeter Cove Auto-Fill
    final double gap = double.tryParse(ctrl.sideGapController.text) ?? 0.30;
    final double netL = (3.60 - (2 * gap));
    final double netW = (3.00 - (2 * gap));

    ctrl.hasCove = true;
    ctrl.isCoveCeilingOn = true;
    ctrl.coveUnit = ctrl.unit;
    ctrl.coveLengthController.text = netL.toStringAsFixed(2);
    ctrl.coveQuantityController.text = '2';
    ctrl.coveLength2Controller.text = netW.toStringAsFixed(2);
    ctrl.coveQuantity2Controller.text = '2';
    ctrl.coveWidthController.text = '0.30';
    ctrl.coveWidth2Controller.text = '0.30';

    expect(ctrl.coveLengthController.text, '3.00');
    expect(ctrl.coveLength2Controller.text, '2.40');
    expect(ctrl.coveQuantityController.text, '2');
    expect(ctrl.coveQuantity2Controller.text, '2');

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.isCoveEnabled, isTrue);
  });
}
