import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/shared_firestore_streams.dart';
import 'gallery_catalog_options.dart';
import 'gallery_photo_item.dart';
import 'gallery_storage_helper.dart';
import 'public_gallery_sync_helper.dart';

class GalleryDataService {
  static DateTime? _lastCloudPullAt;

  static void _addUserUpload(Map<String, GalleryPhotoItem> map, GalleryPhotoItem item, Set<String> deletedKeys) {
    if (PublicGallerySyncHelper.isDisallowedPublic(item)) return;
    if (deletedKeys.contains(item.id) || deletedKeys.contains(item.source.trim())) return;
    map.putIfAbsent(item.source.trim(), () => item);
  }

  static List<GalleryPhotoItem> photosForRoom(List<GalleryPhotoItem> all, String roomName) {
    final lower = roomName.trim().toLowerCase();
    return all.where((p) => !PublicGallerySyncHelper.isDisallowedPublic(p) && (p.roomName.trim().toLowerCase() == lower || p.title.trim().toLowerCase() == lower)).toList();
  }

  static List<GalleryPhotoItem> latestPerRoom(List<GalleryPhotoItem> all) {
    final seen = <String, GalleryPhotoItem>{};
    for (final p in all) { seen.putIfAbsent((p.roomName.trim().isNotEmpty ? p.roomName.trim() : p.id).toLowerCase(), () => p); }
    return seen.values.toList();
  }

  static Future<List<Map<String, dynamic>>> _pullCloudGalleryDocs({bool force = false}) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return const [];
    final now = DateTime.now();
    if (!force && _lastCloudPullAt != null && now.difference(_lastCloudPullAt!).inSeconds < 6) {
      return SharedFirestoreStreams.latestSnapshot('gallery_photos')?.docs.map((d) => {...d.data(), 'id': d.data()['id'] ?? d.id}).toList() ?? const [];
    }
    _lastCloudPullAt = now;
    try {
      await GalleryStorageHelper.flushPendingUploads();
      final snap = await FirebaseFirestore.instance.collection('gallery_photos').get().timeout(const Duration(seconds: 6));
      OfflineFirestoreGuard.recordSuccess();
      return snap.docs.map((d) => {...d.data(), 'id': d.data()['id'] ?? d.id}).toList();
    } catch (e) { OfflineFirestoreGuard.recordError('GalleryDataService.pullCloud', e); return const []; }
  }

  static Future<List<GalleryPhotoItem>> loadUploadedPhotos({List<Map<String, dynamic>> galleryDocs = const [], List<Map<String, dynamic>> siteDocs = const [], bool fetchCloud = false}) async {
    final deletedKeys = await GalleryStorageHelper.loadDeletedKeys(), map = <String, GalleryPhotoItem>{};
    for (final item in await GalleryStorageHelper.loadLocalUploads()) { _addUserUpload(map, item, deletedKeys); }
    final cloudDocs = galleryDocs.isNotEmpty ? galleryDocs : (fetchCloud ? await _pullCloudGalleryDocs() : SharedFirestoreStreams.latestSnapshot('gallery_photos')?.docs.map((d) => {...d.data(), 'id': d.data()['id'] ?? d.id}).toList() ?? const []);
    for (final d in cloudDocs) { _addUserUpload(map, GalleryPhotoItem.fromMap(d, (d['id'] ?? 'gal_${map.length}').toString()), deletedKeys); }
    for (final d in siteDocs) { _addUserUpload(map, GalleryPhotoItem.fromMap(d, (d['id'] ?? 'site_${map.length}').toString()), deletedKeys); }
    final merged = map.values.toList();
    if (cloudDocs.isNotEmpty && merged.isNotEmpty) await GalleryStorageHelper.cacheMergedUploads(merged);
    await PublicGallerySyncHelper.syncGalleryList(merged, deletedKeys);
    return merged;
  }

  static Stream<List<GalleryPhotoItem>> watchAllPhotos() {
    late final StreamController<List<GalleryPhotoItem>> ctrl;
    List<Map<String, dynamic>> galleryDocs = const [], siteDocs = const [];
    final subs = <StreamSubscription>[];
    Future<void> emitNow({bool fetchCloud = false}) async {
      await GalleryCatalogOptions.loadCustomRooms();
      final list = await loadUploadedPhotos(galleryDocs: galleryDocs, siteDocs: siteDocs, fetchCloud: fetchCloud);
      if (!ctrl.isClosed) ctrl.add(list);
    }
    ctrl = StreamController<List<GalleryPhotoItem>>(onListen: () {
      emitNow(); emitNow(fetchCloud: true); subs.add(GalleryStorageHelper.changes.listen((_) => emitNow()));
      if (Firebase.apps.isEmpty) return;
      subs.add(SharedFirestoreStreams.collectionStream('gallery_photos').listen((s) { galleryDocs = s.docs.map((d) => {...d.data(), 'id': d.data()['id'] ?? d.id}).toList(); emitNow(); }, onError: (_) {}));
      subs.add(SharedFirestoreStreams.collectionStream('project_photos').listen((s) { siteDocs = s.docs.map((d) => {...d.data(), 'id': d.data()['id'] ?? d.id}).toList(); emitNow(); }, onError: (_) {}));
    }, onCancel: () => Future.wait(subs.map((s) => s.cancel())));
    return ctrl.stream;
  }
}
