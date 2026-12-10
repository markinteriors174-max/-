import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/quotation.dart';
import '../../../services/pdf_utils/pdf_text_helper.dart';

class SheetQualityStorageHelper {
  static String _getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_quality_spec_$clean';
  }

  static Future<void> saveQualitySpec(Quotation q) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getKey(q.unitNumber);
      final data = {
        'sheetName': q.sheetName,
        'companyBrand': q.companyBrand,
        'sheetWidth': q.sheetWidth,
        'sheetLength': q.sheetLength,
        'sheetThickness': q.sheetThickness,
        'fireResistance': q.fireResistance,
        'moistureResistance': q.moistureResistance,
        'companyWarranty': q.companyWarranty,
        'qualitySummary': q.qualitySummary,
        'isWaterproof': q.isWaterproof,
        'isFireResistant': q.isFireResistant,
        'channelBrand': q.channelBrand,
        'channelWidth': q.channelWidth,
        'channelLength': q.channelLength,
        'channelThickness': q.channelThickness,
        'isChannelRustProof': q.isChannelRustProof,
        'channelAntiRustStatus': q.channelAntiRustStatus,
        'channelBrandQuality': q.channelBrandQuality,
        'includeQualityInPdf': q.includeQualityInPdf,
      };
      await prefs.setString(key, jsonEncode(data));
    } catch (e) {
      debugPrint('saveQualitySpec notice: $e');
    }
  }

  static Future<Quotation> restoreQualitySpec(Quotation q) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getKey(q.unitNumber);
      final raw = prefs.getString(key);
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> map = jsonDecode(raw);
        return q.copyWith(
          sheetName: map['sheetName'] as String? ?? q.sheetName,
          companyBrand: map['companyBrand'] as String? ?? q.companyBrand,
          sheetWidth: map['sheetWidth'] as String? ?? q.sheetWidth,
          sheetLength: map['sheetLength'] as String? ?? q.sheetLength,
          sheetThickness: map['sheetThickness'] as String? ?? q.sheetThickness,
          fireResistance: map['fireResistance'] as String? ?? q.fireResistance,
          moistureResistance: map['moistureResistance'] as String? ?? q.moistureResistance,
          companyWarranty: map['companyWarranty'] as String? ?? q.companyWarranty,
          qualitySummary: map['qualitySummary'] as String? ?? q.qualitySummary,
          isWaterproof: map['isWaterproof'] as bool? ?? q.isWaterproof,
          isFireResistant: map['isFireResistant'] as bool? ?? q.isFireResistant,
          channelBrand: map['channelBrand'] as String? ?? q.channelBrand,
          channelWidth: map['channelWidth'] as String? ?? q.channelWidth,
          channelLength: map['channelLength'] as String? ?? q.channelLength,
          channelThickness: map['channelThickness'] as String? ?? q.channelThickness,
          isChannelRustProof: map['isChannelRustProof'] as bool? ?? q.isChannelRustProof,
          channelAntiRustStatus: PdfTextHelper.cleanEnglishSpec(
            map['channelAntiRustStatus'] as String? ?? q.channelAntiRustStatus,
            fallback: 'Rust-Proof — Heavy Galvanized Zinc Coating',
          ),
          channelBrandQuality: map['channelBrandQuality'] as String? ?? q.channelBrandQuality,
          includeQualityInPdf: map['includeQualityInPdf'] as bool? ?? q.includeQualityInPdf,
        );
      }
    } catch (e) {
      debugPrint('restoreQualitySpec notice: $e');
    }
    return q;
  }
}
