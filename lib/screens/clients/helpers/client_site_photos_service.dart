import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/shared_firestore_streams.dart';
import '../../home/gallery/gallery_local_cache_helper.dart';
import '../../home/gallery/gallery_site_link_service.dart';
import 'client_profile_photo_lookup_helper.dart';
import 'client_site_photo_entry.dart';
import 'client_site_photos_cloud_helper.dart';

class ClientSitePhotosService {
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static final Set<String> _hydratedUnits = <String>{};
  static final Map<String, Future<int>> _inflightCounts = {};
  static void notifyChanged() => revision.value++;

  static bool _isProfileAvatarEntry(ClientSitePhotoEntry e, Client client) {
    final rn = e.roomName.trim().toLowerCase();
    if (e.photoId.startsWith('profile_') || rn == 'profile / site photo') return true;
    final selfie = client.clientSelfie.trim();
    return selfie.isNotEmpty && e.source.trim() == selfie && e.amount <= 0 && e.width <= 0 && e.length <= 0;
  }

  static Iterable<ClientSitePhotoEntry> _cachedSnapshotEntries(Client client) {
    if (Firebase.apps.isEmpty) return const [];
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    final cleanId = ClientSitePhotosCloudHelper.cleanDocId(norm);
    final list = <ClientSitePhotoEntry>[];
    for (final col in const ['clients', 'quotations']) {
      for (final doc in SharedFirestoreStreams.latestSnapshot(col)?.docs ?? const []) {
        final data = doc.data();
        if (ClientService.normalizeUnitNumber((data['unitNumber'] ?? doc.id).toString()) != norm && doc.id != cleanId && doc.id != client.id) continue;
        for (final f in const ['roomPhotos', 'roomPhotoRefs']) {
          if (data[f] is List) {
            list.addAll((data[f] as List).whereType<Map>().map((m) => ClientSitePhotoEntry.fromMap(Map<String, dynamic>.from(m), fallbackClient: client.clientName)).where((e) => !_isProfileAvatarEntry(e, client)));
          }
        }
      }
    }
    return list;
  }

  static Future<int> loadAttachedCount(Client client) async {
    final seen = <String>{};
    for (final unit in <String>{client.unitNumber, if (client.id.isNotEmpty) client.id}) {
      for (final m in await GallerySiteLinkService.loadAttachedRoomPhotos(unit)) {
        final e = ClientSitePhotoEntry.fromMap(m, fallbackClient: client.clientName);
        if (_belongsToClient(m, client) && !_isProfileAvatarEntry(e, client)) seen.add(e.uniqueKey);
      }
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

  static bool _belongsToClient(Map<String, dynamic> m, Client client) {
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    final cleanId = ClientSitePhotosCloudHelper.cleanDocId(norm);
    final rowUnitRaw = (m['unitNumber'] ?? '').toString().trim();
    if (rowUnitRaw.isNotEmpty) {
      final rowNorm = ClientService.normalizeUnitNumber(rowUnitRaw);
      final rowClean = ClientSitePhotosCloudHelper.cleanDocId(rowNorm);
      return rowNorm == norm || (cleanId.isNotEmpty && rowClean == cleanId);
    }
    final rowClientId = (m['clientId'] ?? '').toString().trim();
    if (rowClientId.isNotEmpty) {
      return rowClientId == client.id || (cleanId.isNotEmpty && rowClientId == cleanId);
    }
    return true;
  }

  static Future<List<ClientSitePhotoEntry>> loadPhotosForClient(Client client) async {
    final hidden = await ClientProfilePhotoLookupHelper.loadHiddenKeys(client.unitNumber);
    final byKey = <String, ClientSitePhotoEntry>{};
    final rawCache = <String, Map<String, dynamic>>{};
    final purged = <ClientSitePhotoEntry>[];
    void addRaw(Map<String, dynamic> m) {
      if (!_belongsToClient(m, client)) return;
      final e = ClientSitePhotoEntry.fromMap(m, fallbackClient: client.clientName);
      if (_isProfileAvatarEntry(e, client)) { purged.add(e); return; }
      if (e.source.startsWith('blob:') || (e.source.isEmpty && e.roomName.trim().isEmpty)) return;
      if (hidden.contains(e.photoId) || (e.source.isNotEmpty && hidden.contains(e.source))) return;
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
          if (url.isNotEmpty && !url.startsWith('blob:') && !hidden.contains(url) && !byKey.values.any((e) => e.source == url)) byKey['prog_${url.hashCode}'] = ClientSitePhotoEntry(photoId: url.hashCode.toString(), source: url, roomName: 'Site Progress Photo', clientName: client.clientName, isSiteProgress: true);
        }
      } catch (_) {}
    }
    if (purged.isNotEmpty) {
      final norm = ClientService.normalizeUnitNumber(client.unitNumber);
      await GalleryLocalCacheHelper.writeListSafe(GallerySiteLinkService.roomLinkKey(norm), rawCache.values.toList());
      for (final p in purged) { await ClientSitePhotosCloudHelper.deleteRoomPhoto(client, p, rawCache.values.map(GallerySiteLinkService.toRef).toList()); }
    }
    if (cloudRows.isNotEmpty && rawCache.isNotEmpty) await GalleryLocalCacheHelper.writeListSafe(GallerySiteLinkService.roomLinkKey(client.unitNumber), rawCache.values.toList());
    return byKey.values.toList()..sort((a, b) => b.attachedAt.compareTo(a.attachedAt));
  }

  static Future<void> removeAttachedPhoto(Client client, ClientSitePhotoEntry entry) async {
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    if (entry.isSiteProgress) await ClientProfilePhotoLookupHelper.hidePhotoKey(norm, [entry.source, entry.photoId]);
    final updated = (await GallerySiteLinkService.loadAttachedRoomPhotos(norm)).where((m) => ClientSitePhotoEntry.fromMap(m).uniqueKey != entry.uniqueKey).toList();
    await GalleryLocalCacheHelper.writeListSafe(GallerySiteLinkService.roomLinkKey(norm), updated);
    await ClientSitePhotosCloudHelper.deleteRoomPhoto(client, entry, updated.map(GallerySiteLinkService.toRef).toList());
    notifyChanged();
  }
}
