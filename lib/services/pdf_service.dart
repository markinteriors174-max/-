
import 'dart:typed_data';
import 'package:printing/printing.dart';

import '../models/quotation.dart';
import 'pdf_utils/letter_pad_builder.dart';
import 'pdf_utils/pdf_file_utils.dart';
import 'pdf_generation_service.dart';

class PdfService {
  static Future<String?> generateLetterPad({
    required String title,
    required String recipient,
    required String content,
  }) {
    return LetterPadBuilder.generate(
      title: title,
      recipient: recipient,
      content: content,
    );
  }

  static Future<Uint8List> generateQuotation({
    required String clientName,
    required String clientLocation,
    required String clientPhone,
    required String unitNumber,
    required List<QuotationItem> items,
    required List<MaterialAssignment> materials,
    required List<PaymentRecord> payments,
    required double totalAmount,
    required double paidAmount,
    required double balanceAmount,
    double heightExtra = 0,
    bool includeWastage = false,
    bool includeDigitalSignature = false,
    bool includeBankDetails = false,
    String? revisionNote,
    double? originalAmount,
    String? approvalSignature,
    bool isMaterialList = false,
    String? contractorName,
    String? contractorPhone,
    bool isDispatchList = false,
    double discountPercent = 0,
    String? authorizedName,
    String? authorizedPhone,
    String? authorizedLocation,
    List<Map<String, dynamic>>? selectedTiersList,
    List<Map<String, dynamic>>? rateTiers,
    List<String>? selectedTierIds,
    double? totalSqFt,
    double manualAmount = 0,
    bool includeQualityInPdf = true,
    String? sheetName,
    String? companyBrand,
    String? sheetWidth,
    String? sheetLength,
    String? sheetThickness,
    String? fireResistance,
    String? moistureResistance,
    String? companyWarranty,
    String? qualitySummary,
    bool? isWaterproof,
    bool? isFireResistant,
    String? channelBrand,
    String? channelWidth,
    String? channelLength,
    String? channelThickness,
    bool? isChannelRustProof,
    String? channelAntiRustStatus,
    String? channelBrandQuality,
    double? customAdvanceAmount,
    double? customInstallAmount,
    bool showAdvanceStage = true,
    bool showInstallStage = true,
    bool showFinalStage = true,
  }) {
    return PdfGenerationService.generateQuotation(
      clientName: clientName,
      clientLocation: clientLocation,
      clientPhone: clientPhone,
      unitNumber: unitNumber,
      items: items,
      materials: materials,
      payments: payments,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      balanceAmount: balanceAmount,
      heightExtra: heightExtra,
      includeWastage: includeWastage,
      includeDigitalSignature: includeDigitalSignature,
      includeBankDetails: includeBankDetails,
      revisionNote: revisionNote,
      originalAmount: originalAmount,
      approvalSignature: approvalSignature,
      isMaterialList: isMaterialList,
      contractorName: contractorName,
      contractorPhone: contractorPhone,
      isDispatchList: isDispatchList,
      discountPercent: discountPercent,
      authorizedName: authorizedName,
      authorizedPhone: authorizedPhone,
      authorizedLocation: authorizedLocation,
      includeQualityInPdf: includeQualityInPdf,
      sheetName: sheetName,
      companyBrand: companyBrand,
      sheetWidth: sheetWidth,
      sheetLength: sheetLength,
      sheetThickness: sheetThickness,
      fireResistance: fireResistance,
      moistureResistance: moistureResistance,
      companyWarranty: companyWarranty,
      qualitySummary: qualitySummary,
      isWaterproof: isWaterproof,
      isFireResistant: isFireResistant,
      channelBrand: channelBrand,
      channelWidth: channelWidth,
      channelLength: channelLength,
      channelThickness: channelThickness,
      isChannelRustProof: isChannelRustProof,
      channelAntiRustStatus: channelAntiRustStatus,
      channelBrandQuality: channelBrandQuality,
      selectedTiersList: selectedTiersList,
      customAdvanceAmount: customAdvanceAmount,
      customInstallAmount: customInstallAmount,
      rateTiers: rateTiers,
      selectedTierIds: selectedTierIds,
      totalSqFt: totalSqFt,
      manualAmount: manualAmount,
      showAdvanceStage: showAdvanceStage,
      showInstallStage: showInstallStage,
      showFinalStage: showFinalStage,
    );
  }

  static Future<void> previewPdf(
      Uint8List bytes,
      String fileName,
      ) {
    return PdfFileUtils.previewPdf(bytes, fileName);
  }

  static Future<void> sharePdf(
      Uint8List bytes,
      String fileName,
      ) {
    return Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );
  }

  static Future<String?> saveToSystem(
      Uint8List bytes,
      String fileName,
      ) {
    return PdfFileUtils.saveToSystem(bytes, fileName);
  }
}
