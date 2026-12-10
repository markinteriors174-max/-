import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quotation.dart';
import 'client_service.dart';

class WebQuotationCacheHelper {
  static const String _cacheKey = 'pcm_web_quotations_cache_v1';

  static String _keyFor(Quotation q) {
    final norm = ClientService.normalizeUnitNumber(q.unitNumber);
    return (norm.isNotEmpty ? norm : q.unitNumber).replaceAll('#', '').trim().toLowerCase();
  }

  static Future<List<Quotation>> loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Quotation.fromCloudMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      debugPrint('WebQuotationCacheHelper loadAll notice: $e');
      return const [];
    }
  }

  static Future<void> upsert(Quotation q) async {
    try {
      final list = List<Quotation>.from(await loadAll());
      final targetKey = _keyFor(q);
      if (targetKey.isEmpty) return;

      final idx = list.indexWhere((existing) => _keyFor(existing) == targetKey);
      if (idx >= 0) {
        final existing = list[idx];
        final merged = q.items.isEmpty && existing.items.isNotEmpty
            ? q.copyWith(items: existing.items)
            : q;
        list[idx] = merged;
      } else {
        list.insert(0, q);
      }
      await _saveList(list);
    } catch (e) {
      debugPrint('WebQuotationCacheHelper upsert notice: $e');
    }
  }

  static Future<void> removeByUnit(String unitNumber) async {
    try {
      final targetKey = ClientService.normalizeUnitNumber(unitNumber).replaceAll('#', '').trim().toLowerCase();
      final rawKey = unitNumber.replaceAll('#', '').trim().toLowerCase();
      final list = List<Quotation>.from(await loadAll());
      list.removeWhere((q) {
        final k = _keyFor(q);
        return k == targetKey || k == rawKey;
      });
      await _saveList(list);
    } catch (e) {
      debugPrint('WebQuotationCacheHelper remove notice: $e');
    }
  }

  static Future<void> _saveList(List<Quotation> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.take(100).map((q) => q.toCloudMap()).toList());
    await prefs.setString(_cacheKey, encoded);
  }
}
