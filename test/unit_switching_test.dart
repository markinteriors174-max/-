import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/screens/calculator/units/calculator_unit_helper.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_preview_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('Unit switching converts Feet to Meter, mm, CM, Inches and maintains normalized SqFt area', () {
    final ctrl = CalculatorController();
    ctrl.unit = 'Feet';
    ctrl.lengthController.text = '6';
    ctrl.widthController.text = '4';
    ctrl.quantityController.text = '1';
    ctrl.rateController.text = '100.0';

    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(24.0, 0.001));
    expect(ctrl.livePreviewAmount, closeTo(2400.0, 0.01));

    // Switch to Meter
    CalculatorUnitHelper.handleUnitChange(ctrl, 'Meter');
    expect(double.parse(ctrl.lengthController.text), closeTo(1.83, 0.01));
    expect(double.parse(ctrl.widthController.text), closeTo(1.22, 0.01));
    expect(ctrl.livePreviewAreaSqFt, closeTo(24.0, 0.5));
    expect(ctrl.livePreviewAmount, closeTo(2400.0, 50.0));

    // Switch to mm -> preserves SqFt area
    CalculatorUnitHelper.handleUnitChange(ctrl, 'mm');
    expect(ctrl.livePreviewAreaSqFt, closeTo(24.0, 0.5));

    // Switch to CM -> preserves SqFt area
    CalculatorUnitHelper.handleUnitChange(ctrl, 'CM');
    expect(ctrl.livePreviewAreaSqFt, closeTo(24.0, 0.5));

    // Switch to Inches
    CalculatorUnitHelper.handleUnitChange(ctrl, 'Inches');
    expect(ctrl.livePreviewAreaSqFt, closeTo(24.0, 0.5));
  });

  test('Cove, Center Square, and Center Round unit switching converts dimensions cleanly', () {
    final ctrl = CalculatorController();

    // Cove unit test
    ctrl.hasCove = true;
    ctrl.coveUnit = 'Meter';
    ctrl.coveLengthController.text = '3.05';
    ctrl.coveWidthController.text = '0.30';
    ctrl.coveQuantityController.text = '6';
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(59.09, 0.5));

    // Center Square unit test
    ctrl.hasCove = false;
    ctrl.hasCentralDesign = true;
    ctrl.centralUnit = 'Meter';
    ctrl.centralLengthController.text = '1.20';
    ctrl.centralWidthController.text = '1.20';
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(15.50, 0.5));

    // Center Round unit test
    ctrl.hasCentralDesign = false;
    ctrl.centralLengthController.clear();
    ctrl.centralWidthController.clear();
    ctrl.isCenterCeilingOn = true;
    ctrl.customCenterUnit = 'Feet';
    ctrl.customCenterRadiusController.text = '3';
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    final roundSqFtBefore = ctrl.livePreviewAreaSqFt;
    CalculatorUnitHelper.handleCustomCenterUnitChange(ctrl, 'Inches');
    CalculatorPreviewHelper.updateLivePreview(ctrl);
    expect(ctrl.livePreviewAreaSqFt, closeTo(roundSqFtBefore, 0.5));
  });
}
