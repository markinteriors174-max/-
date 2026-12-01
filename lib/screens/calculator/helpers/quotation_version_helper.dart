import '../../../models/quotation.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/database_service.dart';

class QuotationVersionHelper {
  static String extractBaseUnitNumber(String rawUnit) {
    if (rawUnit.isEmpty) return '';
    final cleaned = rawUnit.replaceAll('#', '').trim();
    final vIdx = cleaned.toUpperCase().lastIndexOf('-V');
    if (vIdx != -1) {
      return cleaned.substring(0, vIdx).trim();
    }
    return cleaned;
  }

  static int extractVersionNumber(String rawUnit) {
    if (rawUnit.isEmpty) return 1;
    final cleaned = rawUnit.replaceAll('#', '').trim();
    final vIdx = cleaned.toUpperCase().lastIndexOf('-V');
    if (vIdx != -1) {
      final vStr = cleaned.substring(vIdx + 2);
      return int.tryParse(vStr) ?? 1;
    }
    return 1;
  }

  static String generateNextVersionId(String baseUnit, List<Quotation> existingVersions) {
    final cleanBase = extractBaseUnitNumber(baseUnit);
    int maxV = 0;
    for (var q in existingVersions) {
      final v = extractVersionNumber(q.unitNumber);
      if (v > maxV) maxV = v;
    }
    final nextV = maxV + 1;
    return '$cleanBase-V$nextV';
  }

  static Map<String, List<Quotation>> groupByClient(List<Quotation> quotations) {
    final Map<String, List<Quotation>> clientMap = {};
    for (var q in quotations) {
      final phone = CalculatorUtils.normalizePhone(q.clientPhone);
      final key = phone.isNotEmpty ? phone : (q.clientName.trim().isNotEmpty ? q.clientName.trim().toUpperCase() : 'SITE DRAFT');
      clientMap.putIfAbsent(key, () => []).add(q);
    }
    for (var key in clientMap.keys) {
      clientMap[key]!.sort((a, b) {
        final vA = extractVersionNumber(a.unitNumber);
        final vB = extractVersionNumber(b.unitNumber);
        if (vA != vB) return vB.compareTo(vA); // Newest version first
        return b.date.compareTo(a.date);
      });
    }
    return clientMap;
  }

  static Future<List<Quotation>> getVersionsForClient(String phone, String name, {String? unitNumber}) async {
    final allQuotes = await DatabaseService.instance.getQuotations();
    final cleanPhone = CalculatorUtils.normalizePhone(phone);
    final cleanName = name.trim().toUpperCase();
    final cleanBaseUnit = unitNumber != null ? extractBaseUnitNumber(unitNumber).toUpperCase() : '';

    final List<Quotation> matches = [];
    for (var q in allQuotes) {
      final qPhone = CalculatorUtils.normalizePhone(q.clientPhone);
      final qName = q.clientName.trim().toUpperCase();
      final qBaseUnit = extractBaseUnitNumber(q.unitNumber).toUpperCase();

      final matchesPhone = cleanPhone.isNotEmpty && qPhone.isNotEmpty && (cleanPhone == qPhone || cleanPhone.contains(qPhone) || qPhone.contains(cleanPhone));
      final matchesName = cleanName.isNotEmpty && cleanName != 'PCM SITE' && cleanName != 'SITE DRAFT' && qName == cleanName;
      final matchesUnit = cleanBaseUnit.isNotEmpty && qBaseUnit.isNotEmpty && (cleanBaseUnit == qBaseUnit || q.unitNumber.toUpperCase().contains(cleanBaseUnit));

      if (matchesPhone || matchesName || matchesUnit) {
        matches.add(q);
      }
    }

    matches.sort((a, b) {
      final vA = extractVersionNumber(a.unitNumber);
      final vB = extractVersionNumber(b.unitNumber);
      if (vA != vB) return vB.compareTo(vA); // Newest version first
      return b.date.compareTo(a.date);
    });

    return matches;
  }
}
