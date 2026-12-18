import '../calculator_controller.dart';
import 'cove_calculation_helper.dart';
import '../../../utils/pcm_math_engine.dart';

class CalculatorPreviewHelper {
  static void updateLivePreview(CalculatorController ctrl) {
    double l = double.tryParse(ctrl.lengthController.text.replaceAll(',', '.')) ?? 0;
    double w = double.tryParse(ctrl.widthController.text.replaceAll(',', '.')) ?? 0;
    double userRate = double.tryParse(ctrl.rateController.text.replaceAll(',', '.')) ?? 0;
    double q = double.tryParse(ctrl.quantityController.text.replaceAll(',', '.')) ?? 1;

    double conversionFactor = PcmMathEngine.getUnitConversionFactor(ctrl.unit);

    double cove1 = 0;
    if (ctrl.isCoveEnabled) {
      if (CoveCalculationHelper.hasRowInputs(ctrl)) {
        cove1 = CoveCalculationHelper.getTotalCoveSqft(ctrl);
        final displayTotal = CoveCalculationHelper.getTotalAreaInRoomUnit(ctrl).toStringAsFixed(2);
        if (ctrl.coveRftController.text != displayTotal) {
          ctrl.coveRftController.text = displayTotal;
        }
      } else {
        double recordedCove = double.tryParse(ctrl.coveRftController.text.replaceAll(',', '.')) ?? 0.0;
        cove1 = recordedCove * CoveCalculationHelper.getConversionFactor(ctrl);
      }
      double coveRate = CoveCalculationHelper.getCustomRate(ctrl);
      if (coveRate > 0 && userRate == 0) userRate = coveRate;
    } else {
      ctrl.coveRftController.clear();
    }

    double cove2 = 0;
    if (ctrl.isCenterEnabled) {
      double centralAreaFactor = conversionFactor;
      if (ctrl.centralUnit.isNotEmpty) {
        centralAreaFactor = PcmMathEngine.getUnitConversionFactor(ctrl.centralUnit);
      }

      double cove2Length = double.tryParse(ctrl.centralLengthController.text.replaceAll(',', '.')) ?? 0.0;
      double cove2Height = double.tryParse(ctrl.centralWidthController.text.replaceAll(',', '.')) ?? 0.0;
      double cove2Qty = double.tryParse(ctrl.centralQuantityController.text.replaceAll(',', '.')) ?? 0.0;
      if (cove2Qty == 0) cove2Qty = 1.0;
      cove2 = cove2Length * cove2Height * cove2Qty;
      
      double extraCentralSum = 0;
      for (var r in ctrl.extraCentralRows) {
        double len = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
        double wid = double.tryParse(r.widthController.text.replaceAll(',', '.')) ?? 0.0;
        double qty = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
        if (qty == 0) qty = 1.0;
        double area = len * wid * qty;
        double convertedRowArea = ctrl.isMetric ? area : (area * centralAreaFactor * (q > 0 ? q : 1.0));
        r.areaController.text = convertedRowArea > 0 ? convertedRowArea.toStringAsFixed(2) : '';
        extraCentralSum += area;
      }
      
      double totalCentralRaw = cove2 + extraCentralSum;
      double convertedCove2 = ctrl.isMetric ? totalCentralRaw : (totalCentralRaw * centralAreaFactor * (q > 0 ? q : 1.0));
      ctrl.centralAreaController.text = convertedCove2 > 0 ? convertedCove2.toStringAsFixed(2) : '';
      cove2 = totalCentralRaw;
    } else {
      ctrl.centralAreaController.clear();
    }

    double customCenterArea = 0;
    if (ctrl.isCenterCeilingOn) {
      double rVal = double.tryParse(ctrl.customCenterRadiusController.text.replaceAll(',', '.')) ?? 0.0;
      double deductionVal = double.tryParse(ctrl.customCenterDeductionController.text.replaceAll(',', '.')) ?? 0.0;

      double ccAreaFactor = conversionFactor;
      if (ctrl.customCenterUnit.isNotEmpty) {
        ccAreaFactor = PcmMathEngine.getUnitConversionFactor(ctrl.customCenterUnit);
      }

      double mainCircumference = 2 * 3.1415926535 * rVal;
      if (rVal > 0) {
        ctrl.customCenterLengthController.text = mainCircumference.toStringAsFixed(2);
      } else {
        ctrl.customCenterLengthController.clear();
      }

      double primaryL = mainCircumference;
      double primaryW = double.tryParse(ctrl.customCenterWidthController.text.replaceAll(',', '.')) ?? 0.0;
      double primaryQ = double.tryParse(ctrl.customCenterQuantityController.text.replaceAll(',', '.')) ?? 1.0;
      if (primaryQ == 0) primaryQ = 1.0;
      double primarySqFt = (primaryL * primaryW * primaryQ) * ccAreaFactor;
      ctrl.customCenterAreaController.text = primarySqFt > 0 ? primarySqFt.toStringAsFixed(2) : '';

      double extraRowsSqFtSum = 0.0;
      for (var r in ctrl.extraCustomCentralRows) {
        String lenText = r.lengthController.text.trim();
        double len = lenText.isEmpty ? (rVal > 0 ? mainCircumference : 0.0) : (double.tryParse(lenText.replaceAll(',', '.')) ?? 0.0);
        if (len == 0.0 && rVal > 0) {
          len = mainCircumference;
        }
        double b = double.tryParse(r.widthController.text.replaceAll(',', '.')) ?? 0.0;
        double qty = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
        if (qty == 0) qty = 1.0;
        double rowSqFt = (len * b * qty) * ccAreaFactor;
        r.areaController.text = rowSqFt > 0 ? rowSqFt.toStringAsFixed(2) : '';
        extraRowsSqFtSum += rowSqFt;
      }

      double fullCircleAreaM2 = 3.1415926535 * rVal * rVal;
      double fullCircleSqFt = fullCircleAreaM2 * ccAreaFactor;
      double deductionAreaM2 = 3.1415926535 * deductionVal * deductionVal;
      double deductionCircleSqFt = deductionAreaM2 * ccAreaFactor;
      double netAreaM2 = deductionVal > 0 ? (fullCircleAreaM2 - deductionAreaM2) : fullCircleAreaM2;
      double netSqFt = deductionVal > 0 ? (fullCircleSqFt - deductionCircleSqFt) : fullCircleSqFt;
      double circleAreaAdd = rVal > 0 ? netSqFt : 0.0;

      ctrl.customCenterCircleRadiusController.text = rVal > 0 ? rVal.toStringAsFixed(1) : '';
      ctrl.customCenterCircleAreaM2Controller.text = rVal > 0 ? netAreaM2.toStringAsFixed(2) : '';
      ctrl.customCenterCircleSqftController.text = rVal > 0 ? netSqFt.toStringAsFixed(2) : '';

      double deductionL = 2 * 3.1415926535 * deductionVal;
      if (deductionVal > 0) {
        ctrl.customCenterDeductionLengthController.text = deductionL.toStringAsFixed(2);
      } else {
        ctrl.customCenterDeductionLengthController.clear();
      }

      double deductionW = double.tryParse(ctrl.customCenterDeductionWidthController.text.replaceAll(',', '.')) ?? 0.0;
      double deductionQ = double.tryParse(ctrl.customCenterDeductionQuantityController.text.replaceAll(',', '.')) ?? 1.0;
      if (deductionQ == 0) deductionQ = 1.0;
      double deductionRowSqFt = deductionVal > 0 ? (deductionL * deductionW * deductionQ) * ccAreaFactor : 0.0;
      ctrl.customCenterDeductionAreaController.text = deductionRowSqFt > 0 ? deductionRowSqFt.toStringAsFixed(2) : '';

      double calculatedCustomCenterArea = primarySqFt + extraRowsSqFtSum + circleAreaAdd + deductionRowSqFt;
      if (ctrl.isCustomCenterApplied || ctrl.isCenterCeilingOn) {
        customCenterArea = calculatedCustomCenterArea;
      } else {
        customCenterArea = 0.0;
      }

      double ccRate = double.tryParse(ctrl.customCenterRateController.text.replaceAll(',', '.')) ?? userRate;
      if (ccRate > 0 && userRate == 0) userRate = ccRate;
    }

    double curtainBoxSqFt = 0;
    if (ctrl.isCurtainBoxEnabled) {
      double cbFactor = PcmMathEngine.getUnitConversionFactor(ctrl.curtainBoxUnit.isNotEmpty ? ctrl.curtainBoxUnit : ctrl.unit);
      double cbL = double.tryParse(ctrl.curtainBoxLengthController.text.replaceAll(',', '.')) ?? 0.0;
      double cbTop = double.tryParse(ctrl.curtainBoxTopController.text.replaceAll(',', '.')) ?? 0.0;
      double cbDrop = double.tryParse(ctrl.curtainBoxWidthController.text.replaceAll(',', '.')) ?? 0.0;
      double cbQ = double.tryParse(ctrl.curtainBoxQuantityController.text.replaceAll(',', '.')) ?? 1.0;
      if (cbQ == 0) cbQ = 1.0;
      int cbSides = ctrl.curtainBoxSideEndsCount;

      double primaryCbRaw = ((cbL * cbTop) + (cbL * cbDrop) + (cbSides * cbTop * cbDrop)) * cbQ;
      double primaryCbDisplay = ctrl.isMetric ? primaryCbRaw : (primaryCbRaw * cbFactor * (q > 0 ? q : 1.0));
      ctrl.curtainBoxAreaController.text = primaryCbDisplay > 0 ? primaryCbDisplay.toStringAsFixed(2) : '';

      double extraCbRawSum = 0;
      for (var r in ctrl.extraCurtainBoxRows) {
        double len = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
        double top = double.tryParse(r.topController.text.replaceAll(',', '.')) ?? 0.0;
        double drop = double.tryParse(r.dropController.text.replaceAll(',', '.')) ?? 0.0;
        double qty = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
        if (qty == 0) qty = 1.0;
        int sides = r.sideEndsCount;
        double rawRow = ((len * top) + (len * drop) + (sides * top * drop)) * qty;
        double rowDisplay = ctrl.isMetric ? rawRow : (rawRow * cbFactor * (q > 0 ? q : 1.0));
        r.areaController.text = rowDisplay > 0 ? rowDisplay.toStringAsFixed(2) : '';
        extraCbRawSum += rawRow;
      }

      double lipW = double.tryParse(ctrl.curtainBoxLipWidthController.text.replaceAll(',', '.')) ?? 0.0;
      double primaryLipRaw = ctrl.curtainBoxHasCoveLip ? (cbL * lipW * cbQ) : 0.0;
      double extraLipRawSum = 0.0;
      for (var r in ctrl.extraCurtainBoxRows) {
        double len = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
        double qty = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
        if (qty == 0) qty = 1.0;
        if (ctrl.curtainBoxHasCoveLip) {
          extraLipRawSum += len * lipW * qty;
        }
      }

      double totalCbRaw = primaryCbRaw + extraCbRawSum + primaryLipRaw + extraLipRawSum;
      curtainBoxSqFt = totalCbRaw * cbFactor * (q > 0 ? q : 1.0);
    } else {
      ctrl.curtainBoxAreaController.clear();
    }

    double effectiveL = l;
    double effectiveW = w;
    if (ctrl.hasSideGap) {
      double gap = double.tryParse(ctrl.sideGapController.text.replaceAll(',', '.')) ?? 0.0;
      if (gap > 0) {
        if (ctrl.sideGapSides == 4) {
          effectiveL = (l - (2 * gap)) > 0 ? (l - (2 * gap)) : 0.0;
          effectiveW = (w - (2 * gap)) > 0 ? (w - (2 * gap)) : 0.0;
        } else {
          effectiveL = l;
          effectiveW = (w - (2 * gap)) > 0 ? (w - (2 * gap)) : 0.0;
        }
      }
    }

    double ceilingAreaSqFt = PcmMathEngine.calculateAreaSqFt(
      length: effectiveL,
      width: effectiveW,
      quantity: q,
      unit: ctrl.unit,
      isAreaUnit: ctrl.isAreaUnit,
    );

    double extraPlainSum = 0;
    for (var r in ctrl.extraPlainRows) {
      double len = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
      double wid = double.tryParse(r.widthController.text.replaceAll(',', '.')) ?? 0.0;
      double qty = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
      extraPlainSum += PcmMathEngine.calculateAreaSqFt(
        length: len,
        width: wid,
        quantity: qty,
        unit: ctrl.unit,
        isAreaUnit: ctrl.isAreaUnit,
      );
    }

    bool isInputsEmptyOrZero = ctrl.lengthController.text.trim().isEmpty ||
        ctrl.widthController.text.trim().isEmpty ||
        ctrl.quantityController.text.trim().isEmpty ||
        l == 0 ||
        w == 0 ||
        q == 0;

    double totalPlainArea = ctrl.isPlainEnabled ? (ceilingAreaSqFt + extraPlainSum) : 0.0;
    double centralAreaFactor = conversionFactor;
    if (ctrl.hasCentralDesign && ctrl.centralUnit.isNotEmpty) {
      centralAreaFactor = PcmMathEngine.getUnitConversionFactor(ctrl.centralUnit);
    }
    double activeCoveSqFt = ctrl.isCoveEnabled ? cove1 : 0.0;
    double activeCentralSqFt = ctrl.isCenterEnabled ? (cove2 * centralAreaFactor * (q > 0 ? q : 1.0)) : 0.0;
    double activeCustomCenterSqFt = ctrl.isCenterEnabled ? customCenterArea : 0.0;
    double activeCurtainBoxSqFt = ctrl.isCurtainBoxEnabled ? curtainBoxSqFt : 0.0;

    double totalArea = totalPlainArea + activeCoveSqFt + activeCentralSqFt + activeCustomCenterSqFt + activeCurtainBoxSqFt;

    ctrl.livePreviewMainAreaSqFt = (isInputsEmptyOrZero && extraPlainSum == 0 && !ctrl.isCenterEnabled && !ctrl.isCoveEnabled && !ctrl.isCurtainBoxEnabled) ? 0.0 : totalPlainArea;
    ctrl.livePreviewAreaSqFt = totalArea;
    double effectiveRate = userRate > 0 ? userRate : 105.0;
    double coveRate = CoveCalculationHelper.getCustomRate(ctrl);
    double centralRate = double.tryParse(ctrl.centralRateController.text.replaceAll(',', '.')) ?? 0.0;
    double ccRate = double.tryParse(ctrl.customCenterRateController.text.replaceAll(',', '.')) ?? 0.0;
    double cbRate = double.tryParse(ctrl.curtainBoxRateController.text.replaceAll(',', '.')) ?? 0.0;

    double coveAmt = ctrl.isCoveEnabled ? PcmMathEngine.calculateAmount(areaSqFt: activeCoveSqFt, rate: coveRate > 0 ? coveRate : effectiveRate) : 0.0;
    double plainAmt = (ctrl.isPlainEnabled && totalPlainArea > 0) ? PcmMathEngine.calculateAmount(areaSqFt: totalPlainArea, rate: effectiveRate) : 0.0;
    double centralAmt = (ctrl.isCenterEnabled && cove2 > 0)
        ? PcmMathEngine.calculateAmount(areaSqFt: activeCentralSqFt, rate: centralRate > 0 ? centralRate : effectiveRate)
        : 0.0;
    double customCenterAmt = (ctrl.isCenterEnabled && activeCustomCenterSqFt > 0)
        ? PcmMathEngine.calculateAmount(areaSqFt: activeCustomCenterSqFt, rate: ccRate > 0 ? ccRate : effectiveRate)
        : 0.0;
    double curtainBoxAmt = (ctrl.isCurtainBoxEnabled && curtainBoxSqFt > 0)
        ? PcmMathEngine.calculateAmount(areaSqFt: activeCurtainBoxSqFt, rate: cbRate > 0 ? cbRate : effectiveRate)
        : 0.0;

    ctrl.livePreviewMainAreaSqFt = (isInputsEmptyOrZero && extraPlainSum == 0 && !ctrl.isCenterEnabled && !ctrl.isCoveEnabled && !ctrl.isCurtainBoxEnabled) ? 0.0 : totalPlainArea;
    ctrl.livePreviewAreaSqFt = totalArea;
    ctrl.livePreviewAmount = plainAmt + coveAmt + centralAmt + customCenterAmt + curtainBoxAmt;

    if (ctrl.lengthController.text.trim().isEmpty &&
        ctrl.widthController.text.trim().isEmpty &&
        ctrl.extraPlainRows.isEmpty &&
        !ctrl.isCenterEnabled &&
        !ctrl.isCoveEnabled &&
        !ctrl.isCurtainBoxEnabled) {
      ctrl.livePreviewMainAreaSqFt = 0.0;
      ctrl.livePreviewAreaSqFt = 0.0;
      ctrl.livePreviewAmount = 0.0;
    }

    ctrl.updateProjectTotals();
    ctrl.notifyUI();
  }
}
