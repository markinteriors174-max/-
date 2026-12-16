import 'dart:convert';
import '../calculator_controller.dart';
import '../../../models/quotation.dart';
import '../../../utils/pcm_math_engine.dart';

class SquareCenterQuotationHelper {
  static void addSquareCenterItems(
    CalculatorController ctrl,
    List<QuotationItem> targetList, {
    required String roomName,
    required String ceilingType,
    required String brandName,
    required double factor,
    required double userRate,
    required double q,
  }) {
    final effUnit = ctrl.centralUnit.isNotEmpty ? ctrl.centralUnit : ctrl.unit;
    final roomQ = q > 0 ? q : 1.0;
    targetList.removeWhere((item) =>
        item.roomName == roomName &&
        (item.designName == 'Square Design' || item.designName == 'Center Design' || item.hasCentralDesign));

    final cL = double.tryParse(ctrl.centralLengthController.text.replaceAll(',', '.')) ?? 0.0;
    final cW = double.tryParse(ctrl.centralWidthController.text.replaceAll(',', '.')) ?? 0.0;
    final cQRaw = double.tryParse(ctrl.centralQuantityController.text.replaceAll(',', '.')) ?? 1.0;
    final primaryRowQty = cQRaw == 0 ? 1.0 : cQRaw;
    final primaryRawArea = cL * cW * primaryRowQty;

    double extraRowsRawSum = 0.0;
    final List<Map<String, dynamic>> extraRowsData = [];

    for (final r in ctrl.extraCentralRows) {
      final rL = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
      final rW = double.tryParse(r.widthController.text.replaceAll(',', '.')) ?? 0.0;
      final rQRaw = double.tryParse(r.quantityController.text.replaceAll(',', '.')) ?? 1.0;
      final rQty = rQRaw == 0 ? 1.0 : rQRaw;
      final rArea = rL * rW * rQty;
      if (rArea > 0 || rL > 0 || rW > 0) {
        extraRowsRawSum += rArea;
        extraRowsData.add({'l': rL, 'w': rW, 'q': rQty});
      }
    }

    final combinedRawArea = primaryRawArea + extraRowsRawSum;
    if (combinedRawArea <= 0 && cL <= 0 && cW <= 0) return;

    final nativeTotal = combinedRawArea * roomQ;
    final itemSqFt = nativeTotal * factor;
    final amt = PcmMathEngine.calculateAmount(areaSqFt: itemSqFt, rate: userRate);
    final extraRowsJson = extraRowsData.isNotEmpty ? jsonEncode(extraRowsData) : null;

    targetList.add(QuotationItem(
      roomName: roomName,
      ceilingType: ceilingType,
      unit: effUnit,
      length: cL,
      width: cW,
      height: 0,
      quantity: roomQ,
      area: itemSqFt,
      rate: userRate,
      amount: amt,
      brandName: brandName,
      designName: 'Center Design',
      sheetName: extraRowsJson,
      floor: ctrl.selectedFloor,
      roomNumber: ctrl.roomNumberController.text.trim(),
      colorPattern: ctrl.selectedColorPattern,
      hasCentralDesign: true,
      centralArea: combinedRawArea,
      centralLength: cL,
      centralWidth: cW,
      centralQuantity: primaryRowQty,
      centralUnit: effUnit,
      centralRate: userRate,
    ));
  }
}
