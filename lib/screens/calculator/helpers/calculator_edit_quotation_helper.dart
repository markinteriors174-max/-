import 'dart:convert';
import '../calculator_controller.dart';
import '../../../models/quotation.dart';
import '../../../utils/calculator_utils.dart';
import '../../../utils/pcm_math_engine.dart';
import 'square_center_quotation_helper.dart';
import 'round_center_quotation_helper.dart';
import 'cove_calculation_helper.dart';

class CalculatorEditQuotationHelper {
  static bool updateQuotationItem(CalculatorController ctrl, int index, Function(String) onError) {
    if (index < 0 || index >= ctrl.currentItems.length) return false;
    
    final existingItem = ctrl.currentItems[index];

    double l = double.tryParse(ctrl.lengthController.text) ?? 0;
    double w = double.tryParse(ctrl.widthController.text) ?? 0;
    double h = double.tryParse(ctrl.heightController.text) ?? 0;
    double t = double.tryParse(ctrl.thicknessController.text) ?? 0;
    double userRate = double.tryParse(ctrl.rateController.text) ?? 0;
    double q = double.tryParse(ctrl.quantityController.text) ?? 1;

    if (ctrl.selectedDesign == null || ctrl.selectedDesign!.trim().isEmpty) {
      ctrl.selectedDesign = 'Plain Ceiling';
    }

    double factor = PcmMathEngine.getUnitConversionFactor(ctrl.unit);

    final roomName = ctrl.selectedRoom == 'Other' ? (ctrl.roomController.text.isEmpty ? 'Custom Room' : ctrl.roomController.text) : (ctrl.selectedRoom ?? 'General');
    final ceilingType = ((ctrl.selectedCeilingType == 'Other' || ctrl.selectedCeilingType == 'More') && ctrl.customCeilingController.text.trim().isNotEmpty)
        ? ctrl.customCeilingController.text.trim()
        : (ctrl.selectedCeilingType ?? 'Gypsum Board');
    final rawBrand = (ctrl.selectedBrand == 'Other' || ctrl.selectedBrand == 'More') ? ctrl.brandController.text : (ctrl.selectedBrand ?? ctrl.brandController.text);
    final rawChannel = (ctrl.selectedChannel == 'Other' || ctrl.selectedChannel == 'More') ? ctrl.channelController.text : (ctrl.selectedChannel ?? ctrl.channelController.text);
    final brandName = CalculatorUtils.sanitizeBrandName((rawBrand.isNotEmpty && rawChannel.isNotEmpty)
        ? '$rawBrand • $rawChannel'
        : (rawBrand.isNotEmpty ? rawBrand : rawChannel));
    
    String baseDesignName = ctrl.selectedDesign == 'Other' 
        ? (ctrl.designController.text.isEmpty ? roomName : ctrl.designController.text) 
        : (ctrl.selectedDesign == 'Plain Design' || ctrl.selectedDesign == 'Plain Ceiling' || ctrl.selectedDesign == 'Ceiling Design' || ctrl.selectedDesign == 'Plain'
            ? 'Plain Ceiling' 
            : ctrl.selectedDesign!);

    double effL = l;
    double effW = w;
    if (ctrl.hasSideGap) {
      double gap = double.tryParse(ctrl.sideGapController.text.replaceAll(',', '.')) ?? 0.0;
      if (gap > 0) {
        if (ctrl.sideGapSides == 4) {
          effL = (l - (2 * gap)) > 0 ? (l - (2 * gap)) : 0.0;
          effW = (w - (2 * gap)) > 0 ? (w - (2 * gap)) : 0.0;
        } else {
          effL = l;
          effW = (w - (2 * gap)) > 0 ? (w - (2 * gap)) : 0.0;
        }
      }
    }

    double ceilingArea = ctrl.isPlainEnabled ? (ctrl.isAreaUnit ? (effL * effW) : effL) : 0.0;

    List<QuotationItem> newItems = [];
    
    // 1. Main Area Item
    if (ctrl.isPlainEnabled && (ceilingArea > 0 || (effL > 0 && effW > 0))) {
      double nativeArea = ceilingArea * q;
      double itemSqFt = nativeArea * factor;
      double itemAmount = PcmMathEngine.calculateAmount(areaSqFt: itemSqFt, rate: userRate);
      newItems.add(QuotationItem(
        roomName: roomName, ceilingType: ceilingType, unit: ctrl.unit, length: effL, width: effW, height: h, quantity: q, area: itemSqFt,
        rate: userRate, amount: itemAmount, thickness: t, brandName: brandName, designName: baseDesignName, isCeilingDesign: ctrl.isCeilingDesign,
        floor: ctrl.selectedFloor,
        roomNumber: ctrl.roomNumberController.text.trim(),
        colorPattern: ctrl.selectedColorPattern,
      ));
    }

    // Extra Plain Items
    for (var r in ctrl.extraPlainRows) {
      double len = double.tryParse(r.lengthController.text) ?? 0.0;
      double wid = double.tryParse(r.widthController.text) ?? 0.0;
      double qty = double.tryParse(r.quantityController.text) ?? 1.0;
      double area = ctrl.isAreaUnit ? (len * wid * qty) : (len * qty);
      if (area > 0) {
        double nativeArea = area * q;
        double itemSqFt = nativeArea * factor;
        double itemAmount = PcmMathEngine.calculateAmount(areaSqFt: itemSqFt, rate: userRate);
        newItems.add(QuotationItem(
          roomName: roomName, ceilingType: ceilingType, unit: ctrl.unit, length: len, width: wid, height: 0, quantity: q, area: itemSqFt,
          rate: userRate, amount: itemAmount, thickness: t, brandName: brandName, designName: baseDesignName, isCeilingDesign: ctrl.isCeilingDesign,
          floor: ctrl.selectedFloor,
          roomNumber: ctrl.roomNumberController.text.trim(),
          colorPattern: ctrl.selectedColorPattern,
        ));
      }
    }

    // 2. Cove Items (Single Consolidated Entry)
    final double recordedCoveSqft = CoveCalculationHelper.parseNum(ctrl.coveRftController.text);
    if (ctrl.isCoveEnabled && recordedCoveSqft > 0) {
      double cL = CoveCalculationHelper.parseNum(ctrl.coveLengthController.text);
      double cH = CoveCalculationHelper.parseNum(ctrl.coveWidthController.text);
      double qL = CoveCalculationHelper.parseNum(ctrl.coveQuantityController.text);
      if (qL == 0.0) qL = 1.0;
      double cW = CoveCalculationHelper.parseNum(ctrl.coveLength2Controller.text);
      double cH2 = CoveCalculationHelper.parseNum(ctrl.coveWidth2Controller.text);
      if (cH2 == 0.0) cH2 = cH;
      if (cH == 0.0) cH = cH2;
      double qW = CoveCalculationHelper.parseNum(ctrl.coveQuantity2Controller.text);
      if (qW == 0.0) qW = 1.0;

      final double coveFactor = CoveCalculationHelper.getConversionFactor(ctrl);
      final String coveUnit = CoveCalculationHelper.effectiveUnit(ctrl);

      double extraCoveRowsSum = 0.0;
      final List<Map<String, dynamic>> extraCoveData = [];

      for (var r in ctrl.extraCoveRows) {
        double len = CoveCalculationHelper.parseNum(r.lengthController.text);
        double hgt = CoveCalculationHelper.parseNum(r.widthController.text);
        double qty = CoveCalculationHelper.parseNum(r.quantityController.text);
        if (qty == 0.0) qty = 1.0;
        double area = CoveCalculationHelper.getExtraRowNative(r, ctrl);
        if (area > 0 || len > 0 || hgt > 0) {
          extraCoveRowsSum += area;
          extraCoveData.add({'l': len, 'w': hgt, 'q': qty});
        }
      }

      final double primaryCoveArea =
          CoveCalculationHelper.getLengthRowNative(ctrl) +
          CoveCalculationHelper.getWidthRowNative(ctrl) +
          (ctrl.coveCurveSqft / coveFactor) +
          extraCoveRowsSum;
      final double nativeCoveArea = primaryCoveArea > 0
          ? primaryCoveArea
          : (recordedCoveSqft > 0 ? recordedCoveSqft : 0.0);

      double coveRate = CoveCalculationHelper.getCustomRate(ctrl);
      if (coveRate <= 0) coveRate = userRate > 0 ? userRate : 105.0;

      final Map<String, dynamic> coveJsonMap = {
        'cL': cL, 'cH': cH, 'qL': qL,
        'cW': cW, 'cH2': cH2, 'qW': qW,
        'curve': ctrl.coveCurveSqft,
        'extras': extraCoveData,
      };
      final String coveJsonStr = jsonEncode(coveJsonMap);

      if (nativeCoveArea > 0) {
        double nativeTotal = primaryCoveArea > 0 ? (nativeCoveArea * q) : nativeCoveArea;
        double itemSqFt = nativeTotal * coveFactor;
        double itemAmount = PcmMathEngine.calculateAmount(areaSqFt: itemSqFt, rate: coveRate);
        newItems.add(QuotationItem(
          roomName: roomName,
          ceilingType: ceilingType,
          unit: coveUnit,
          length: cL > 0 ? cL : l,
          width: cH > 0 ? cH : (cH2 > 0 ? cH2 : w),
          height: 0,
          quantity: q,
          area: itemSqFt,
          rate: coveRate,
          amount: itemAmount,
          brandName: brandName,
          designName: 'Cove Light',
          sheetName: coveJsonStr,
          floor: ctrl.selectedFloor,
          roomNumber: ctrl.roomNumberController.text.trim(),
          colorPattern: ctrl.selectedColorPattern,
          hasCove: true,
          coveRft: nativeTotal,
          coveRate: coveRate,
          coveLength: cL,
          coveWidth: cH,
          coveQuantity: qL,
          coveLength2: cW,
          coveWidth2: cH2,
          coveQuantity2: qW,
          coveUnit: coveUnit,
        ));
      }
    }

    // 3. Center Items
    if (ctrl.isCenterEnabled) {
      if (ctrl.activeCenterType == 'Custom Center') {
        final ccUnit = ctrl.customCenterUnit.isNotEmpty ? ctrl.customCenterUnit : ctrl.unit;
        final ccFactor = PcmMathEngine.getUnitConversionFactor(ccUnit);
        final ccRate = CoveCalculationHelper.parseNum(ctrl.customCenterRateController.text);
        RoundCenterQuotationHelper.addRoundCenterItems(
          ctrl,
          newItems,
          roomName: roomName,
          ceilingType: ceilingType,
          brandName: brandName,
          factor: ccFactor,
          userRate: ccRate > 0 ? ccRate : (userRate > 0 ? userRate : 105.0),
          q: q,
        );
      } else {
        final cUnit = ctrl.centralUnit.isNotEmpty ? ctrl.centralUnit : ctrl.unit;
        final cFactor = PcmMathEngine.getUnitConversionFactor(cUnit);
        final cRate = CoveCalculationHelper.parseNum(ctrl.centralRateController.text);
        SquareCenterQuotationHelper.addSquareCenterItems(
          ctrl,
          newItems,
          roomName: roomName,
          ceilingType: ceilingType,
          brandName: brandName,
          factor: cFactor,
          userRate: cRate > 0 ? cRate : (userRate > 0 ? userRate : 105.0),
          q: q,
        );
      }
    }

    // 4. Curtain Box Items
    if (ctrl.isCurtainBoxEnabled) {
      final cbUnit = ctrl.curtainBoxUnit.isNotEmpty ? ctrl.curtainBoxUnit : ctrl.unit;
      final cbFactor = PcmMathEngine.getUnitConversionFactor(cbUnit);
      final cbRate = CoveCalculationHelper.parseNum(ctrl.curtainBoxRateController.text);
      final userCbRate = cbRate > 0 ? cbRate : (userRate > 0 ? userRate : 105.0);

      newItems.removeWhere((item) => item.roomName == roomName && (item.designName == 'Curtain Box' || item.designName == 'Curtain Box + Cove Light'));

      final cbL = double.tryParse(ctrl.curtainBoxLengthController.text.replaceAll(',', '.')) ?? 0.0;
      final cbTop = double.tryParse(ctrl.curtainBoxTopController.text.replaceAll(',', '.')) ?? 0.0;
      final cbDrop = double.tryParse(ctrl.curtainBoxWidthController.text.replaceAll(',', '.')) ?? 0.0;
      final cbQRaw = double.tryParse(ctrl.curtainBoxQuantityController.text.replaceAll(',', '.')) ?? 1.0;
      final primaryCbQty = cbQRaw == 0 ? 1.0 : cbQRaw;
      final cbSides = ctrl.curtainBoxSideEndsCount;

      final primaryCbRawArea = ((cbL * cbTop) + (cbL * cbDrop) + (cbSides * cbTop * cbDrop)) * primaryCbQty;

      final lipW = double.tryParse(ctrl.curtainBoxLipWidthController.text.replaceAll(',', '.')) ?? 0.0;
      final primaryLipRawArea = ctrl.curtainBoxHasCoveLip ? (cbL * lipW * primaryCbQty) : 0.0;

      double extraCbRawSum = 0.0;
      double extraLipRawSum = 0.0;
      final List<Map<String, dynamic>> extraCbData = [];

      for (final r in ctrl.extraCurtainBoxRows) {
        final rL = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
        final rTop = double.tryParse(r.topController.text.replaceAll(',', '.')) ?? 0.0;
        final rDrop = double.tryParse(r.dropController.text.replaceAll(',', '.')) ?? 0.0;
        final rQRaw = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
        final rQty = rQRaw == 0 ? 1.0 : rQRaw;
        final rSides = r.sideEndsCount;

        final rArea = ((rL * rTop) + (rL * rDrop) + (rSides * rTop * rDrop)) * rQty;
        if (rArea > 0 || rL > 0 || rTop > 0 || rDrop > 0) {
          extraCbRawSum += rArea;
          if (ctrl.curtainBoxHasCoveLip) {
            extraLipRawSum += rL * lipW * rQty;
          }
          extraCbData.add({'l': rL, 'top': rTop, 'drop': rDrop, 'q': rQty, 'sides': rSides});
        }
      }

      final combinedCbRaw = primaryCbRawArea + extraCbRawSum + primaryLipRawArea + extraLipRawSum;
      if (combinedCbRaw > 0 || cbL > 0 || cbDrop > 0) {
        final nativeCbTotal = combinedCbRaw * q;
        final cbSqFt = nativeCbTotal * cbFactor;
        final cbAmt = PcmMathEngine.calculateAmount(areaSqFt: cbSqFt, rate: userCbRate);
        final String designLabel = ctrl.curtainBoxHasCoveLip ? 'Curtain Box + Cove Light' : 'Curtain Box';

        final Map<String, dynamic> cbMeta = {
          'top': cbTop,
          'drop': cbDrop,
          'sides': cbSides,
          'hasLip': ctrl.curtainBoxHasCoveLip,
          'lipW': lipW,
          'extras': extraCbData,
        };
        final extraCbJson = jsonEncode(cbMeta);

        newItems.add(QuotationItem(
          roomName: roomName,
          ceilingType: ceilingType,
          unit: cbUnit,
          length: cbL,
          width: cbDrop,
          height: 0,
          quantity: q,
          area: cbSqFt,
          rate: userCbRate,
          amount: cbAmt,
          brandName: brandName,
          designName: designLabel,
          sheetName: extraCbJson,
          floor: ctrl.selectedFloor,
          roomNumber: ctrl.roomNumberController.text.trim(),
          colorPattern: ctrl.selectedColorPattern,
          centralQuantity: primaryCbQty,
          centralUnit: cbUnit,
        ));
      }
    }

    // Preserve original Plain Design item if only design addons were added via edit
    if (existingItem.designName.toLowerCase().contains('plain') && newItems.every((it) => !it.designName.toLowerCase().contains('plain'))) {
      if (existingItem.area > 0) {
        newItems.insert(0, existingItem);
      }
    }

    if (newItems.isEmpty && h == 0) { 
      onError('Enter Dimensions, Area or Design elements!'); 
      return false;
    }

    if (newItems.isNotEmpty) {
      ctrl.currentItems.removeAt(index);
      ctrl.currentItems.insertAll(index, newItems);
    }

    ctrl.manualAmountController.clear();
    ctrl.updateProjectTotals(); 
    ctrl.resetInputs();
    ctrl.triggerAutoSave(); 
    ctrl.notifyUI();
    return true;
  }
}
