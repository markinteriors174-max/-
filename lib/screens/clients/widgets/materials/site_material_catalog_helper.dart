import '../../../../services/database_schema.dart';
import '../../../../services/database_service.dart';

class SiteMaterialCatalogHelper {
  static const String customSentinel = '+ Custom / Add New Item';

  static Map<String, List<Map<String, dynamic>>> getFallbackCatalog() {
    return DatabaseSchema.getDefaultMaterialDictionary();
  }

  static Future<Map<String, List<Map<String, dynamic>>>> getCatalog() async {
    try {
      final dict = await DatabaseService.instance.getMaterialDictionary();
      if (dict.isNotEmpty) return dict;
    } catch (_) {}
    return getFallbackCatalog();
  }

  static String normalizeUnit(String rawUnit) {
    final u = rawUnit.toLowerCase().trim();
    if (u.contains('sheet')) return 'Sheets';
    if (u.contains('box')) return 'Boxes';
    if (u.contains('bag')) return 'Bags';
    if (u.contains('roll')) return 'Rolls';
    if (u.contains('packet')) return 'Packets';
    if (u.contains('meter') || u.contains('m')) return 'Meters';
    if (u.contains('kg')) return 'kg';
    if (u.contains('length')) return 'Lengths';
    return 'Nos';
  }
}
