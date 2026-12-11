import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/pcm_photo_branding_service.dart';
import '../../../services/shared_firestore_streams.dart';
import 'gallery_local_cache_helper.dart';
import 'gallery_photo_item.dart';
import 'gallery_storage_helper.dart';

class PublicGallerySyncHelper {
  static const String cacheKey = 'pcm_public_gallery_cache_v1';
  static final Set<String> _syncedIds = <String>{};
  static List<GalleryPhotoItem> latestCached = const [];
  static final StreamController<void> _changes = StreamController<void>.broadcast();

  static bool isDisallowedPublic(GalleryPhotoItem item) {
    final src = item.source.trim();
    if (src.isEmpty || src.startsWith('blob:') || GalleryStorageHelper.isBuiltInAsset(item)) return true;
    final idL = item.id.trim().toLowerCase(), rmL = item.roomName.trim().toLowerCase();
    return idL.startsWith('profile_') || idL.startsWith('client_selfie') || rmL == 'profile / site photo' || rmL.contains('site progress');
  }

  static Future<Map<String, dynamic>?> toPublicMap(GalleryPhotoItem item) async {
    if (isDisallowedPublic(item)) return null;
    final b = await PcmPhotoBrandingService.ensureLoaded();
    return {
      'id': item.id, 'title': item.title, 'roomName': item.roomName, 'category': 'Uploaded',
      'source': item.source, 'isAsset': false, 'boardName': item.boardName,
      'widthM': item.widthM, 'lengthM': item.lengthM, 'unitLabel': item.unitLabel,
      'subtitle': item.boardName.isNotEmpty ? 'Board: ${item.boardName}' : '',
      'brandingPhone': b.phoneNumber, 'youtubeUrl': b.youtubeUrl, 'facebookUrl': b.facebookUrl,
      'instagramUrl': b.instagramUrl, 'qrPayload': b.qrPayload, 'publishedAtMs': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static Future<void> publishItem(GalleryPhotoItem item) async {
    final map = await toPublicMap(item); if (map == null) return;
    _syncedIds.add(item.id);
    latestCached = [item, ...latestCached.where((e) => e.id != item.id && e.source != item.source)];
    final cur = (await GalleryLocalCacheHelper.readList(cacheKey)).where((e) => e['id'] != item.id).toList();
    await GalleryLocalCacheHelper.writeListSafe(cacheKey, [map, ...cur], maxItems: 40);
    _changes.add(null);
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    try { await FirebaseFirestore.instance.collection('public_gallery').doc(item.id).set({...map, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 6)); } catch (_) {}
  }

  static Future<void> syncGalleryList(List<GalleryPhotoItem> items, Set<String> deletedKeys) async {
    final safeRows = <Map<String, dynamic>>[], mem = <GalleryPhotoItem>[];
    for (final it in items) {
      if (isDisallowedPublic(it) || deletedKeys.contains(it.id) || deletedKeys.contains(it.source)) continue;
      final map = await toPublicMap(it);
      if (map != null) { safeRows.add(map); mem.add(it); }
    }
    if (safeRows.isNotEmpty) { latestCached = mem; await GalleryLocalCacheHelper.writeListSafe(cacheKey, safeRows, maxItems: 40); _changes.add(null); }
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    for (final map in safeRows) {
      final id = map['id'].toString(); if (!_syncedIds.add(id)) continue;
      try { await FirebaseFirestore.instance.collection('public_gallery').doc(id).set({...map, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 5)); } catch (_) {}
    }
  }

  static Future<void> deletePublicItem(GalleryPhotoItem item) async {
    _syncedIds.remove(item.id);
    latestCached = latestCached.where((e) => e.id != item.id && e.source != item.source).toList();
    final kept = (await GalleryLocalCacheHelper.readList(cacheKey)).where((e) => e['id'] != item.id && e['source'] != item.source).toList();
    await GalleryLocalCacheHelper.writeListSafe(cacheKey, kept, maxItems: 40);
    _changes.add(null);
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline && item.id.isNotEmpty) {
      try { await FirebaseFirestore.instance.collection('public_gallery').doc(item.id).delete().timeout(const Duration(seconds: 4)); } catch (_) {}
    }
  }

  static Stream<List<GalleryPhotoItem>> watchPublicGallery() {
    late final StreamController<List<GalleryPhotoItem>> ctrl;
    final subs = <StreamSubscription>[];
    Future<void> emit() async {
      final del = await GalleryStorageHelper.loadDeletedKeys(), map = <String, GalleryPhotoItem>{};
      for (final row in await GalleryLocalCacheHelper.readList(cacheKey)) {
        final it = GalleryPhotoItem.fromMap(row, (row['id'] ?? '').toString());
        if (!isDisallowedPublic(it) && !del.contains(it.id) && !del.contains(it.source)) map.putIfAbsent(it.source, () => it);
      }
      if (Firebase.apps.isNotEmpty) {
        for (final col in const ['public_gallery', 'gallery_photos']) {
          for (final d in SharedFirestoreStreams.latestSnapshot(col)?.docs ?? const []) {
            final it = GalleryPhotoItem.fromMap({...d.data(), 'id': d.data()['id'] ?? d.id}, d.id);
            if (!isDisallowedPublic(it) && !del.contains(it.id) && !del.contains(it.source)) map.putIfAbsent(it.source, () => it);
          }
        }
      }
      if (!ctrl.isClosed) ctrl.add(map.values.toList());
    }
    ctrl = StreamController<List<GalleryPhotoItem>>(onListen: () {
      emit(); subs.add(_changes.stream.listen((_) => emit())); subs.add(GalleryStorageHelper.changes.listen((_) => emit()));
      if (Firebase.apps.isEmpty) return;
      for (final col in const ['public_gallery', 'gallery_photos']) { subs.add(SharedFirestoreStreams.collectionStream(col).listen((_) => emit(), onError: (_) {})); }
    }, onCancel: () => Future.wait(subs.map((s) => s.cancel())));
    return ctrl.stream;
  }
}
