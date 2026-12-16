import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/quotation.dart';
import 'client_service.dart';
import 'firebase_boot_helper.dart';
import 'offline_firestore_guard.dart';
import 'safe_preferences.dart';

class FrozenQuotationSnapshotService {
  static String _cleanSiteId(String unit) =>
      ClientService.normalizeUnitNumber(unit).replaceAll('#', '').replaceAll('/', '_').trim();

  static String _cacheKey(String siteId) => 'pcm_frozen_snapshots_${siteId}_v1';

  static Future<void> saveSnapshot(Quotation q, {bool syncCloud = true}) async {
    final siteId = _cleanSiteId(q.unitNumber);
    if (siteId.isEmpty || siteId == 'PCM-' || q.items.isEmpty) return;
    final existing = await loadSnapshots(q.unitNumber, fetchCloud: false);
    final vNum = existing.length + 1;
    final versionId = 'V${vNum}_${DateTime.now().millisecondsSinceEpoch}';
    final nowIso = DateTime.now().toIso8601String();
    final snap = <String, dynamic>{
      'versionId': versionId,
      'versionLabel': 'V$vNum',
      'siteId': siteId,
      'unitNumber': ClientService.normalizeUnitNumber(q.unitNumber),
      'savedAt': nowIso,
      ...q.toCloudMap(),
    };
    final updated = [snap, ...existing];
    final prefs = await SafePreferences.getInstance();
    await prefs?.setString(_cacheKey(siteId), jsonEncode(updated));
    if (syncCloud && Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        await FirebaseBootHelper.ensureAuthSession();
        final db = FirebaseFirestore.instance;
        await db.collection('sites').doc(siteId).set({...snap, 'updatedAtServer': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
        await db.collection('sites').doc(siteId).collection('snapshots').doc(versionId).set(snap).timeout(const Duration(seconds: 5));
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('FrozenSnapshot.save', e);
      }
    }
  }

  static Future<List<Map<String, dynamic>>> loadSnapshots(String unitNumber, {bool fetchCloud = true}) async {
    final siteId = _cleanSiteId(unitNumber);
    if (siteId.isEmpty || siteId == 'PCM-') return const [];
    final prefs = await SafePreferences.getInstance();
    final byId = <String, Map<String, dynamic>>{};
    final raw = prefs?.getString(_cacheKey(siteId));
    if (raw != null && raw.isNotEmpty) {
      try {
        for (final e in (jsonDecode(raw) as List).whereType<Map>()) {
          final m = Map<String, dynamic>.from(e);
          final vid = (m['versionId'] ?? m['savedAt'] ?? '').toString();
          if (vid.isNotEmpty) byId[vid] = m;
        }
      } catch (_) {}
    }
    if (fetchCloud && Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        final qs = await FirebaseFirestore.instance.collection('sites').doc(siteId).collection('snapshots').get().timeout(const Duration(seconds: 5));
        for (final d in qs.docs) {
          byId.putIfAbsent(d.id, () => {...d.data(), 'versionId': d.id});
        }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('FrozenSnapshot.load', e);
      }
    }
    final list = byId.values.toList()..sort((a, b) => (b['savedAt'] ?? '').toString().compareTo((a['savedAt'] ?? '').toString()));
    if (list.isNotEmpty) await prefs?.setString(_cacheKey(siteId), jsonEncode(list));
    return list;
  }

  static Quotation toQuotation(Map<String, dynamic> snap) => Quotation.fromCloudMap(snap);
}
