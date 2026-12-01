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

  static Future<List<Quotation>> getVersionsForClient(String phone, String name) async {
    final allQuotes = await DatabaseService.instance.getQuotations();
    final grouped = groupByClient(allQuotes);
    final cleanPhone = CalculatorUtils.normalizePhone(phone);
    final key = cleanPhone.isNotEmpty ? cleanPhone : (name.trim().isNotEmpty ? name.trim().toUpperCase() : 'SITE DRAFT');
    return grouped[key] ?? [];
  }
}
