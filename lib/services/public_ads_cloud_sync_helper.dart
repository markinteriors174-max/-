import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/offline_firestore_guard.dart';
import '../services/safe_preferences.dart';
import '../services/shared_firestore_streams.dart';

class PublicAdsCloudSyncHelper {
  static const List<String> adCollections = ['public_ads', 'advertisements', 'offer_banners', 'promo_banners', 'site_ads'];
  static const String _cacheKey = 'pcm_public_ads_cache_v1', _deletedKey = 'pcm_public_ads_deleted_v1';
  static final StreamController<void> _changes = StreamController<void>.broadcast();
  static Stream<void> get changes => _changes.stream;
  static bool isDefaultId(String id) => id.startsWith('default_') || id == 'banner_1' || id == 'banner_2';

  static Map<String, dynamic> normalizeAdMap(Map<String, dynamic> raw, String fallbackId) {
    final id = (raw['id'] ?? fallbackId).toString().trim();
    final media = (raw['mediaUrl'] ?? raw['imageUrl'] ?? raw['photoUrl'] ?? raw['photoBase64'] ?? '').toString().trim();
    final pctNum = (raw['discountPercent'] as num?)?.toDouble() ?? double.tryParse((raw['discount'] ?? raw['percentage'] ?? '').toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final pctLabel = pctNum > 0 ? '${pctNum.toStringAsFixed(0)}% OFF' : (raw['discount']?.toString() ?? 'SPECIAL OFFER');
    final isVid = raw['isVideo'] == true || raw['mediaType'] == 'video';
    return {
      ...raw, 'id': id, 'title': (raw['title'] ?? '').toString().trim(), 'subtitle': (raw['subtitle'] ?? '').toString().trim(),
      'tag': (raw['tag'] ?? 'PCM WAYANAD SPECIAL').toString().trim(), 'mediaType': isVid ? 'video' : 'image',
      'mediaUrl': media, 'imageUrl': media, 'photoUrl': media, 'discountPercent': pctNum, 'discount': pctLabel,
      'discountPercentage': pctLabel, 'percentage': pctLabel, 'isVideo': isVid, 'isActive': raw['isActive'] != false && raw['status'] != 'inactive',
      'status': (raw['isActive'] != false && raw['status'] != 'inactive') ? 'active' : 'inactive',
      'updatedAtIso': (raw['updatedAtIso'] ?? DateTime.now().toIso8601String()).toString(),
    };
  }

  static Future<Set<String>> _loadDeleted() async {
    try { final r = (await SafePreferences.getInstance())?.getString(_deletedKey); return (r == null || r.isEmpty) ? <String>{} : Set<String>.from(jsonDecode(r) as List); } catch (_) { return <String>{}; }
  }

  static Future<List<Map<String, dynamic>>> loadCachedAds() async {
    try {
      final del = await _loadDeleted(), raw = (await SafePreferences.getInstance())?.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return const [];
      return (jsonDecode(raw) as List).whereType<Map>().map((m) => normalizeAdMap(Map<String, dynamic>.from(m), '')).where((m) => m['id'].toString().isNotEmpty && !del.contains(m['id'])).toList();
    } catch (_) { return const []; }
  }

  static Future<void> _saveCache(List<Map<String, dynamic>> items) async {
    try { final p = await SafePreferences.getInstance(); await p?.setString(_cacheKey, jsonEncode(items.take(30).toList())); } catch (_) {}
    _changes.add(null);
  }

  static Future<void> publishAdMap(String id, Map<String, dynamic> payload) async {
    final norm = normalizeAdMap(payload, id);
    final del = (await _loadDeleted())..remove(norm['id']);
    try { await (await SafePreferences.getInstance())?.setString(_deletedKey, jsonEncode(del.toList())); } catch (_) {}
    final cur = (await loadCachedAds()).where((e) => e['id'] != norm['id']).toList();
    await _saveCache([norm, ...cur]);
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.shouldAttemptCloud()) return;
    final cloud = {...norm, 'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp()};
    for (final col in adCollections) {
      try { await FirebaseFirestore.instance.collection(col).doc(norm['id'].toString()).set(cloud, SetOptions(merge: true)).timeout(const Duration(seconds: 5)); } catch (_) {}
    }
  }

  static Future<void> deleteAdEverywhere(String id) async {
    final clean = id.trim();
    if (clean.isEmpty) return;
    final del = {...await _loadDeleted(), clean};
    try { await (await SafePreferences.getInstance())?.setString(_deletedKey, jsonEncode(del.toList())); } catch (_) {}
    await _saveCache((await loadCachedAds()).where((e) => e['id'] != clean).toList());
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.shouldAttemptCloud()) return;
    for (final col in adCollections) { try { await FirebaseFirestore.instance.collection(col).doc(clean).delete().timeout(const Duration(seconds: 4)); } catch (_) {} }
  }

  static Stream<List<Map<String, dynamic>>> watchPublicAds() {
    late final StreamController<List<Map<String, dynamic>>> ctrl;
    final subs = <StreamSubscription>[];
    Future<void> emit() async {
      final del = await _loadDeleted(), map = <String, Map<String, dynamic>>{};
      for (final c in await loadCachedAds()) { map[c['id'].toString()] = c; }
      if (Firebase.apps.isNotEmpty) {
        for (final col in adCollections) {
          for (final d in SharedFirestoreStreams.latestSnapshot(col)?.docs ?? const []) {
            if (!del.contains(d.id) && d.data()['isDeleted'] != true) map[d.id] = normalizeAdMap(d.data(), d.id);
          }
        }
      }
      final list = map.values.where((m) => m['isActive'] == true && !del.contains(m['id'])).toList();
      if (list.any((m) => !isDefaultId(m['id'].toString()))) list.removeWhere((m) => isDefaultId(m['id'].toString()));
      list.sort((a, b) => (b['updatedAtIso'] ?? '').toString().compareTo((a['updatedAtIso'] ?? '').toString()));
      if (!ctrl.isClosed) ctrl.add(list);
    }
    ctrl = StreamController<List<Map<String, dynamic>>>(onListen: () {
      emit();
      subs.add(changes.listen((_) => emit()));
      if (Firebase.apps.isEmpty) return;
      for (final col in adCollections) { subs.add(SharedFirestoreStreams.collectionStream(col).listen((_) => emit(), onError: (_) {})); }
    }, onCancel: () => Future.wait(subs.map((s) => s.cancel())));
    return ctrl.stream;
  }
}
