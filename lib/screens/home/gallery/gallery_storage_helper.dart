import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/safe_preferences.dart';
import 'gallery_image_compressor.dart';
import 'gallery_local_cache_helper.dart';
import 'gallery_photo_item.dart';

class GalleryStorageHelper {
  static const String _cacheKey = 'pcm_gallery_uploads_v1';
  static const String _deletedKey = 'pcm_gallery_deleted_ids_v1';
  static const String _pendingKey = 'pcm_gallery_pending_v1';
  static final StreamController<void> _localChangeCtrl = StreamController<void>.broadcast();
  static Stream<void> get changes => _localChangeCtrl.stream;

  static bool isBuiltInAsset(GalleryPhotoItem item) => item.isAsset || item.source.trim().startsWith('assets/');

  static Future<Set<String>> loadDeletedKeys() async {
    try {
      final raw = (await SafePreferences.getInstance())?.getString(_deletedKey);
      return (raw == null || raw.isEmpty) ? const <String>{} : Set<String>.from(jsonDecode(raw) as List);
    } catch (_) {
      return const <String>{};
    }
  }

  static Future<List<GalleryPhotoItem>> loadLocalUploads() async {
    final rows = await GalleryLocalCacheHelper.readList(_cacheKey);
    return rows.map((e) => GalleryPhotoItem.fromMap(e, '')).where((it) => it.source.isNotEmpty && !it.source.startsWith('blob:') && !isBuiltInAsset(it)).toList();
  }

  static Future<void> cacheMergedUploads(List<GalleryPhotoItem> items) async {
    final clean = items.where((it) => it.source.isNotEmpty && !it.source.startsWith('blob:') && !isBuiltInAsset(it)).map((e) => e.toMap()).toList();
    await GalleryLocalCacheHelper.writeListSafe(_cacheKey, clean, maxItems: 40);
  }

  static Future<bool> _pushCloud(Map<String, dynamic> map, String id) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return false;
    try {
      await FirebaseFirestore.instance.collection('gallery_photos').doc(id).set({...map, 'createdAtMs': DateTime.now().millisecondsSinceEpoch, 'createdAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 8));
      OfflineFirestoreGuard.recordSuccess();
      return true;
    } catch (e) {
      OfflineFirestoreGuard.recordError('GalleryStorageHelper.pushCloud', e);
      return false;
    }
  }

  static Future<void> flushPendingUploads() async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    final pending = await GalleryLocalCacheHelper.readList(_pendingKey);
    if (pending.isEmpty) return;
    final remaining = <Map<String, dynamic>>[];
    for (final row in pending) {
      final id = (row['id'] ?? '').toString();
      if (id.isEmpty) continue;
      if (!await _pushCloud(row, id)) remaining.add(row);
    }
    await GalleryLocalCacheHelper.writeListSafe(_pendingKey, remaining, maxItems: 20);
  }

  static Future<GalleryPhotoItem> saveUpload({required String roomName, required double widthM, required double lengthM, required String boardName, required Uint8List imageBytes}) async {
    final id = 'gal_${DateTime.now().millisecondsSinceEpoch}';
    final source = await GalleryImageCompressor.compressToDataUri(imageBytes);
    final item = GalleryPhotoItem(id: id, title: roomName, category: 'Uploaded', source: source, isAsset: false, subtitle: 'Board: $boardName', roomName: roomName, widthM: widthM, lengthM: lengthM, boardName: boardName);
    final updated = [item, ...(await loadLocalUploads()).where((e) => e.id != item.id)];
    await GalleryLocalCacheHelper.writeListSafe(_cacheKey, updated.map((e) => e.toMap()).toList(), maxItems: 40);
    _localChangeCtrl.add(null);
    if (!await _pushCloud(item.toMap(), id)) {
      final pend = [item.toMap(), ...(await GalleryLocalCacheHelper.readList(_pendingKey)).where((e) => e['id'] != id)];
      await GalleryLocalCacheHelper.writeListSafe(_pendingKey, pend, maxItems: 20);
    }
    return item;
  }

  static Future<void> deletePhoto(GalleryPhotoItem item) async {
    if (isBuiltInAsset(item)) return;
    final kept = (await loadLocalUploads()).where((e) => e.id != item.id && e.source != item.source).toList();
    await GalleryLocalCacheHelper.writeListSafe(_cacheKey, kept.map((e) => e.toMap()).toList(), maxItems: 40);
    final prefs = await SharedPreferences.getInstance();
    final deleted = {...await loadDeletedKeys(), if (item.id.isNotEmpty) item.id, if (item.source.isNotEmpty) item.source};
    await prefs.setString(_deletedKey, jsonEncode(deleted.toList()));
    _localChangeCtrl.add(null);
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline && item.id.isNotEmpty) {
      for (final col in const ['gallery_photos', 'project_photos']) {
        try { await FirebaseFirestore.instance.collection(col).doc(item.id).delete(); } catch (_) {}
      }
    }
  }
}
