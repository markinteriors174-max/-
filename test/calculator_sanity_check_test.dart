// PROTECTED MODULE - DO NOT MODIFY OR OVERWRITE THIS FILE
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/calculator/protected/unified_room_calculator_card.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/calculator_preview_helper.dart';

void main() {
  test('Protected Calculator Constants Sanity Check', () {
    expect(CalculatorConstants.defaultUnit, 'Meter');
    expect(CalculatorConstants.defaultRate, 105.0);
  });

  test('Protected Calculator Controller Defaults Sanity Check', () {
    final ctrl = CalculatorController();
    expect(ctrl.unit, 'Meter');
    expect(ctrl.centralUnit, 'Meter');
    expect(ctrl.customCenterUnit, 'Meter');
    expect(ctrl.coveUnit, 'Meter');
    expect(ctrl.rateController.text, '105.0');
    expect(ctrl.centralRateController.text, '105.0');
    expect(ctrl.customCenterRateController.text, '105.0');
    expect(ctrl.coveRateController.text, '105.0');
  });

  test('Protected Calculator Math Formulas Sanity Check', () {
    // 1. Circumference: 2 * pi * r
    final circum = CalculatorMath.calculateCircumference(2.0);
    expect(circum, closeTo(12.56637, 0.0001));

    // 2. Corner deduction: border1 + border2
    final netW = CalculatorMath.calculateNetWidth(5.0, 1.2, 0.8);
    expect(netW, closeTo(3.0, 0.0001));

    // 3. Meter to SQFT conversion: * 10.7639104
    final sqft = CalculatorMath.convertToSqFt(2.0, 'Meter');
    expect(sqft, closeTo(21.52782, 0.0001));
  });

  test('Plain Area and Total Calculation Sanity Check for Meter Unit', () {
    final ctrl = CalculatorController();
    ctrl.unit = 'Meter';
    ctrl.lengthController.text = '3';
    ctrl.widthController.text = '3';
    ctrl.quantityController.text = '1';
    ctrl.rateController.text = '105.0';

    CalculatorPreviewHelper.updateLivePreview(ctrl);

    expect(ctrl.livePreviewMainAreaSqFt, closeTo(96.875, 0.01));
    expect(ctrl.livePreviewAmount, closeTo(10171.90, 0.1));
  });

  test('Multi-Unit Consistency Test Across Meter, Feet, SqFt, Inches, CM, mm', () {
    const rate = 65.0;

    // 1. Feet
    final ctrlFeet = CalculatorController();
    ctrlFeet.unit = 'Feet';
    ctrlFeet.lengthController.text = '10.01';
    ctrlFeet.widthController.text = '10.01';
    ctrlFeet.rateController.text = rate.toString();
    CalculatorPreviewHelper.updateLivePreview(ctrlFeet);
    expect(ctrlFeet.livePreviewAreaSqFt, closeTo(100.20, 0.5));
    expect(ctrlFeet.livePreviewAmount, closeTo(6513.01, 1.0));

    // 2. SqFt
    final ctrlSqFt = CalculatorController();
    ctrlSqFt.unit = 'SqFt';
    ctrlSqFt.lengthController.text = '10.01';
    ctrlSqFt.widthController.text = '10.01';
    ctrlSqFt.rateController.text = rate.toString();
    CalculatorPreviewHelper.updateLivePreview(ctrlSqFt);
    expect(ctrlSqFt.livePreviewAreaSqFt, closeTo(100.20, 0.5));
    expect(ctrlSqFt.livePreviewAmount, closeTo(6513.01, 1.0));

    // 3. Inches
    final ctrlInches = CalculatorController();
    ctrlInches.unit = 'Inches';
    ctrlInches.lengthController.text = '120.12';
    ctrlInches.widthController.text = '120.12';
    ctrlInches.rateController.text = rate.toString();
    CalculatorPreviewHelper.updateLivePreview(ctrlInches);
    expect(ctrlInches.livePreviewAreaSqFt, closeTo(100.20, 0.5));
    expect(ctrlInches.livePreviewAmount, closeTo(6513.01, 1.0));

    // 4. Meter
    final ctrlMeter = CalculatorController();
    ctrlMeter.unit = 'Meter';
    ctrlMeter.lengthController.text = '3.05';
    ctrlMeter.widthController.text = '3.05';
    ctrlMeter.rateController.text = rate.toString();
    CalculatorPreviewHelper.updateLivePreview(ctrlMeter);
    expect(ctrlMeter.livePreviewAreaSqFt, closeTo(100.13, 0.5));
    expect(ctrlMeter.livePreviewAmount, closeTo(6508.53, 1.0));

    // 5. CM
    final ctrlCM = CalculatorController();
    ctrlCM.unit = 'CM';
    ctrlCM.lengthController.text = '305.10';
    ctrlCM.widthController.text = '305.10';
    ctrlCM.rateController.text = rate.toString();
    CalculatorPreviewHelper.updateLivePreview(ctrlCM);
    expect(ctrlCM.livePreviewAreaSqFt, closeTo(100.20, 0.5));
    expect(ctrlCM.livePreviewAmount, closeTo(6513.01, 1.0));

    // 6. mm
    final ctrlMM = CalculatorController();
    ctrlMM.unit = 'mm';
    ctrlMM.lengthController.text = '3051.00';
    ctrlMM.widthController.text = '3051.00';
    ctrlMM.rateController.text = rate.toString();
    CalculatorPreviewHelper.updateLivePreview(ctrlMM);
    expect(ctrlMM.livePreviewAreaSqFt, closeTo(100.20, 0.5));
    expect(ctrlMM.livePreviewAmount, closeTo(6513.01, 1.0));
  });
}
