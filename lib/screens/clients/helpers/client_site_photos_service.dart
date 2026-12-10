import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/shared_firestore_streams.dart';
import '../../home/gallery/gallery_local_cache_helper.dart';
import '../../home/gallery/gallery_site_link_service.dart';
import 'client_site_photo_entry.dart';
import 'client_site_photos_cloud_helper.dart';

class ClientSitePhotosService {
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static final Set<String> _hydratedUnits = <String>{};
  static final Map<String, Future<int>> _inflightCounts = {};
  static void notifyChanged() => revision.value++;

  static Iterable<ClientSitePhotoEntry> _cachedSnapshotEntries(Client client) {
    if (Firebase.apps.isEmpty) return const [];
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    final cleanId = ClientSitePhotosCloudHelper.cleanDocId(norm);
    final list = <ClientSitePhotoEntry>[];
    for (final col in const ['clients', 'quotations']) {
      for (final doc in SharedFirestoreStreams.latestSnapshot(col)?.docs ?? const []) {
        final data = doc.data();
        final docUnit = ClientService.normalizeUnitNumber((data['unitNumber'] ?? doc.id).toString());
        if (docUnit == norm || doc.id == cleanId || doc.id == client.id) {
          for (final field in const ['roomPhotos', 'roomPhotoRefs']) {
            if (data[field] is List) list.addAll((data[field] as List).whereType<Map>().map((m) => ClientSitePhotoEntry.fromMap(Map<String, dynamic>.from(m), fallbackClient: client.clientName)));
          }
        }
      }
    }
    return list;
  }

  static Future<int> loadAttachedCount(Client client) async {
    final seen = <String>{};
    for (final unit in <String>{client.unitNumber, if (client.id.isNotEmpty) client.id}) {
      for (final m in await GallerySiteLinkService.loadAttachedRoomPhotos(unit)) { seen.add(ClientSitePhotoEntry.fromMap(m, fallbackClient: client.clientName).uniqueKey); }
    }
    for (final e in _cachedSnapshotEntries(client)) { seen.add(e.uniqueKey); }
    return seen.length;
  }

  static Future<int> hydrateFromCloudIfNeeded(Client client) async {
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    if (_hydratedUnits.contains(norm) || Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return loadAttachedCount(client);
    return _inflightCounts.putIfAbsent(norm, () async {
      try {
        final items = await loadPhotosForClient(client);
        _hydratedUnits.add(norm);
        return items.length;
      } finally { _inflightCounts.remove(norm); }
    });
  }

  static double computeTotal(List<ClientSitePhotoEntry> items) => items.fold<double>(0.0, (s, e) => s + e.amount);

  static Future<List<ClientSitePhotoEntry>> loadPhotosForClient(Client client) async {
    final byKey = <String, ClientSitePhotoEntry>{};
    final rawCache = <String, Map<String, dynamic>>{};
    void addRaw(Map<String, dynamic> m) {
      final e = ClientSitePhotoEntry.fromMap(m, fallbackClient: client.clientName);
      if (e.source.startsWith('blob:') || (e.source.isEmpty && e.roomName.trim().isEmpty)) return;
      byKey.putIfAbsent(e.uniqueKey, () => e);
      rawCache.putIfAbsent(e.uniqueKey, () => m);
    }
    for (final unit in <String>{client.unitNumber, if (client.id.isNotEmpty) client.id}) {
      for (final m in await GallerySiteLinkService.loadAttachedRoomPhotos(unit)) { addRaw(m); }
    }
    await GallerySiteLinkService.flushPending(client);
    final cloudRows = await ClientSitePhotosCloudHelper.fetchCloudRoomPhotos(client);
    for (final m in cloudRows) { addRaw(m); }
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        for (final url in await ClientService.instance.fetchProjectPhotos(client.unitNumber)) {
          if (url.isNotEmpty && !url.startsWith('blob:') && !byKey.values.any((e) => e.source == url)) {
            final p = ClientSitePhotoEntry(photoId: url.hashCode.toString(), source: url, roomName: 'Site Progress Photo', clientName: client.clientName, isSiteProgress: true);
            byKey.putIfAbsent(p.uniqueKey, () => p);
          }
        }
      } catch (_) {}
    }
    if (cloudRows.isNotEmpty && rawCache.isNotEmpty) await GalleryLocalCacheHelper.writeListSafe(GallerySiteLinkService.roomLinkKey(client.unitNumber), rawCache.values.toList());
    return byKey.values.toList()..sort((a, b) => b.attachedAt.compareTo(a.attachedAt));
  }

  static Future<void> removeAttachedPhoto(Client client, ClientSitePhotoEntry entry) async {
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    final existing = await GallerySiteLinkService.loadAttachedRoomPhotos(norm);
    final updated = existing.where((m) => ClientSitePhotoEntry.fromMap(m).uniqueKey != entry.uniqueKey).toList();
    await GalleryLocalCacheHelper.writeListSafe(GallerySiteLinkService.roomLinkKey(norm), updated);
    await ClientSitePhotosCloudHelper.deleteRoomPhoto(client, entry, updated.map(GallerySiteLinkService.toRef).toList());
    notifyChanged();
  }
}
