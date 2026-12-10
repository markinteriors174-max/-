import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/safe_preferences.dart';

class GalleryLocalCacheHelper {
  static Future<List<Map<String, dynamic>>> readList(String key) async {
    try {
      final prefs = await SafePreferences.getInstance();
      final raw = prefs?.getString(key);
      if (raw == null || raw.isEmpty) return const [];
      return (jsonDecode(raw) as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> writeListSafe(String key, List<Map<String, dynamic>> items, {int maxItems = 10000}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trimmed = items.length > maxItems ? items.sublist(0, maxItems) : items;
      for (int cap = trimmed.length; cap >= 0; cap = cap > 24 ? (cap * 3 ~/ 4) : (cap > 1 ? 1 : 0)) {
        try {
          await prefs.setString(key, jsonEncode(trimmed.take(cap).toList()));
          return;
        } catch (_) {
          if (cap == 0) return;
        }
      }
    } catch (_) {}
  }
}
