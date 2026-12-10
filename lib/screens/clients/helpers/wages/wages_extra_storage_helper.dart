import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/customer_sync_service.dart';

class WagesExtraStorageHelper {
  static Future<double> loadAvailableCash(String unitNumber, String satKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
      final val = prefs.getDouble('pcm_avail_cash_${clean}_$satKey');
      if (val != null) return val;
      final cloudVal = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'availCash_$satKey');
      if (cloudVal != null && cloudVal is num) return cloudVal.toDouble();
    } catch (_) {}
    return 0.0;
  }

  static Future<void> saveAvailableCash(String unitNumber, String satKey, double amount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
      await prefs.setDouble('pcm_avail_cash_${clean}_$satKey', amount);
      CustomerSyncService.instance.syncCustomFieldToCloud(unitNumber, 'availCash_$satKey', amount).catchError((_) {});
    } catch (_) {}
  }

  static Future<double> loadCarriedDebt(String unitNumber, String workerName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
      final val = prefs.getDouble('pcm_carried_debt_${clean}_$workerName');
      if (val != null) return val;
      final cloudVal = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'carriedDebt_$workerName');
      if (cloudVal != null && cloudVal is num) return cloudVal.toDouble();
    } catch (_) {}
    return 0.0;
  }

  static Future<void> saveCarriedDebt(String unitNumber, String workerName, double amount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
      await prefs.setDouble('pcm_carried_debt_${clean}_$workerName', amount);
      CustomerSyncService.instance.syncCustomFieldToCloud(unitNumber, 'carriedDebt_$workerName', amount).catchError((_) {});
    } catch (_) {}
  }

  static Future<Map<String, String>> loadGreenTimestamps(String unitNumber, String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> map = jsonDecode(raw);
        return map.map((k, v) => MapEntry(k, v.toString()));
      }
      final cloudData = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'siteGreenStamps');
      if (cloudData != null && cloudData is Map) {
        return cloudData.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  static Future<void> saveGreenTimestamps(String unitNumber, String key, Map<String, String> stamps) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(stamps);
      await prefs.setString(key, raw);
      CustomerSyncService.instance.syncCustomFieldToCloud(unitNumber, 'siteGreenStamps', stamps).catchError((_) {});
    } catch (_) {}
  }
}
