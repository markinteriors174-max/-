import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import '../models/quotation.dart';
import 'pdf_utils/quotation_builder.dart';

class PdfGenerationService {
  // 31-day pastel color matrix keyed to DateTime.now().day
  static final List<PdfColor> dayColors = [
    PdfColor.fromInt(0xfffff0f5), // Day 1  — LavenderBlush
    PdfColor.fromInt(0xfff0f8ff), // Day 2  — AliceBlue
    PdfColor.fromInt(0xfff5f5dc), // Day 3  — Beige
    PdfColor.fromInt(0xfffff8dc), // Day 4  — Cornsilk
    PdfColor.fromInt(0xffe0f7fa), // Day 5  — Cyan Tint
    PdfColor.fromInt(0xfffff9e6), // Day 6  — Soft Amber
    PdfColor.fromInt(0xfff0f4f8), // Day 7  — Slate Pastel
    PdfColor.fromInt(0xfffff0f0), // Day 8  — Soft Rose
    PdfColor.fromInt(0xfffaf0e6), // Day 9  — Linen
    PdfColor.fromInt(0xfff3e5f5), // Day 10 — Soft Purple
    PdfColor.fromInt(0xfffff8e1), // Day 11 — Soft Amber
    PdfColor.fromInt(0xffe0ffff), // Day 12 — LightCyan
    PdfColor.fromInt(0xfff5fffa), // Day 13 — MintCream
    PdfColor.fromInt(0xffffe4e1), // Day 14 — MistyRose
    PdfColor.fromInt(0xffFFFacd), // Day 15 — LemonChiffon
    PdfColor.fromInt(0xffffe4b5), // Day 16 — Moccasin Light
    PdfColor.fromInt(0xffffefd5), // Day 17 — PapayaWhip
    PdfColor.fromInt(0xfffff8e7), // Day 18 — Cosmic Latte
    PdfColor.fromInt(0xfff0ffff), // Day 19 — Azure
    PdfColor.fromInt(0xffe8f5e9), // Day 20 — Soft Green
    PdfColor.fromInt(0xffe1f5fe), // Day 21 — Soft Blue
    PdfColor.fromInt(0xfff9fbe7), // Day 22 — Soft Lime
    PdfColor.fromInt(0xfffff5ee), // Day 23 — Seashell
    PdfColor.fromInt(0xfff8f8ff), // Day 24 — GhostWhite
    PdfColor.fromInt(0xfff0fff0), // Day 25 — Honeydew
    PdfColor.fromInt(0xffe6e6fa), // Day 26 — Lavender
    PdfColor.fromInt(0xfffdf5e6), // Day 27 — OldLace
    PdfColor.fromInt(0xfff4f9f4), // Day 28 — Soft Emerald
    PdfColor.fromInt(0xfffafff2), // Day 29 — Light Lime Tint
    PdfColor.fromInt(0xffFFFdf0), // Day 30 — Ivory Premium
    PdfColor.fromInt(0xfffff2f2), // Day 31 — Soft Coral Tint
  ];

  static const PdfColor discountBgColor = PdfColor.fromInt(0xfffff3e0);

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
    double? customAdvanceAmount,
    double? customInstallAmount,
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
    String? clientPhotoSource,
    List<String> extraPhotoSources = const [],
    bool showAdvanceStage = true,
    bool showInstallStage = true,
    bool showFinalStage = true,
  }) async {
    final bytes = await QuotationBuilder.generate(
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
      customAdvanceAmount: customAdvanceAmount,
      customInstallAmount: customInstallAmount,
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
      selectedTiersList: selectedTiersList,
      rateTiers: rateTiers,
      selectedTierIds: selectedTierIds,
      totalSqFt: totalSqFt,
      manualAmount: manualAmount,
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
      clientPhotoSource: clientPhotoSource,
      extraPhotoSources: extraPhotoSources,
      showAdvanceStage: showAdvanceStage,
      showInstallStage: showInstallStage,
      showFinalStage: showFinalStage,
    );
    if (bytes.isNotEmpty) {
      return bytes;
    }
    throw Exception('Failed to generate Madhu Original PDF Quotation.');
  }
}
