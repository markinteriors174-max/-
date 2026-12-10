import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/customer_sync_service.dart';
import 'wages_models.dart';
import 'wages_extra_storage_helper.dart';

class WagesStorageHelper {
  static const List<String> defaultTeamWorkers = [
    'രാജീവൻ',
    'മാധു',
    'ഗോകുൽ',
    'ജിത്തു',
    'ശിവാനന്ദ്',
  ];

  static String getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_wages_$clean';
  }

  static String getRosterKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_roster_$clean';
  }

  static String getGreenKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_green_stamps_$clean';
  }

  static Future<List<RosterWorker>> loadRoster(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(getRosterKey(unitNumber));
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => RosterWorker.fromMap(Map<String, dynamic>.from(e))).toList();
      }
      final cloudData = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'siteWorkerRoster');
      if (cloudData != null && cloudData is List) {
        return cloudData.map((e) => RosterWorker.fromMap(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}

    return defaultTeamWorkers.asMap().entries.map((e) {
      return RosterWorker(
        id: (e.key + 1).toString(),
        name: e.value,
        dailyRate: 1000.0,
      );
    }).toList();
  }

  static Future<void> saveRoster(String unitNumber, List<RosterWorker> roster) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(roster.map((r) => r.toMap()).toList());
      await prefs.setString(getRosterKey(unitNumber), raw);
      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'siteWorkerRoster',
        roster.map((r) => r.toMap()).toList(),
      ).catchError((_) {});
    } catch (_) {}
  }

  static Future<List<SiteWageEntry>> loadWages(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(getKey(unitNumber));
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => SiteWageEntry.fromMap(Map<String, dynamic>.from(e))).toList();
      }
      final cloudData = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'siteWageEntries');
      if (cloudData != null && cloudData is List) {
        return cloudData.map((e) => SiteWageEntry.fromMap(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveWages(String unitNumber, List<SiteWageEntry> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((i) => i.toMap()).toList());
      await prefs.setString(getKey(unitNumber), raw);

      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'siteWageEntries',
        items.map((i) => i.toMap()).toList(),
      ).catchError((_) {});

      for (var item in items) {
        CustomerSyncService.instance.archiveWageEntryToCloud(unitNumber, item.toMap()).catchError((_) {});
      }
    } catch (_) {}
  }

  static Future<double> loadAvailableCash(String unitNumber, String satKey) =>
      WagesExtraStorageHelper.loadAvailableCash(unitNumber, satKey);

  static Future<void> saveAvailableCash(String unitNumber, String satKey, double amount) =>
      WagesExtraStorageHelper.saveAvailableCash(unitNumber, satKey, amount);

  static Future<double> loadCarriedDebt(String unitNumber, String workerName) =>
      WagesExtraStorageHelper.loadCarriedDebt(unitNumber, workerName);

  static Future<void> saveCarriedDebt(String unitNumber, String workerName, double amount) =>
      WagesExtraStorageHelper.saveCarriedDebt(unitNumber, workerName, amount);

  static Future<Map<String, String>> loadGreenTimestamps(String unitNumber) =>
      WagesExtraStorageHelper.loadGreenTimestamps(unitNumber, getGreenKey(unitNumber));

  static Future<void> saveGreenTimestamps(String unitNumber, Map<String, String> stamps) =>
      WagesExtraStorageHelper.saveGreenTimestamps(unitNumber, getGreenKey(unitNumber), stamps);
}
