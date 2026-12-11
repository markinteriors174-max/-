import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../../models/client_model.dart';
import '../../../models/quotation.dart';
import '../../../services/client_service.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/quotation_db_service.dart';
import '../../../services/shared_firestore_streams.dart';
import '../../../services/site_folder_merge_helper.dart';
import '../../../services/web_quotation_cache_helper.dart';
import '../../clients/helpers/client_site_photos_cloud_helper.dart';
import '../../clients/helpers/client_site_photos_service.dart';
import 'gallery_image_compressor.dart';
import 'gallery_local_cache_helper.dart';
import 'gallery_photo_item.dart';
import 'gallery_room_design_line.dart';

class GallerySiteLinkService {
  static int _seq = 0;
  static String roomLinkKey(String unit) {
    final cleaned = ClientService.normalizeUnitNumber(unit).replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '');
    return (cleaned.isEmpty || cleaned == 'PCM-') ? 'pcm_site_room_photos_unscoped' : 'pcm_site_room_photos_$cleaned';
  }
  static const String _pendingKey = 'pcm_site_room_pending_v1';

  static Map<String, dynamic> toRef(Map<String, dynamic> r) => {'entryId': r['entryId'], 'photoId': r['photoId'], 'roomName': r['roomName'], 'width': r['width'], 'length': r['length'], 'unit': r['unit'], 'rate': r['rate'], 'amount': r['amount'], 'boardName': r['boardName'], 'designs': r['designs'], 'attachedAt': r['attachedAt']};

  static Future<List<Client>> loadSiteClients() async {
    final merged = <String, Client>{};
    for (final c in await SiteFolderMergeHelper.loadCachedClients()) { SiteFolderMergeHelper.mergeClient(merged, c, c.id); }
    try {
      SiteFolderMergeHelper.mergeLocalQuotations(merged, await WebQuotationCacheHelper.loadAll());
      if (!kIsWeb) SiteFolderMergeHelper.mergeLocalQuotations(merged, await QuotationDbService.instance.getQuotations());
    } catch (_) {}
    if (Firebase.apps.isNotEmpty) {
      SiteFolderMergeHelper.mergeSnapshot(merged, SharedFirestoreStreams.latestSnapshot('clients'));
      SiteFolderMergeHelper.mergeSnapshot(merged, SharedFirestoreStreams.latestSnapshot('quotations'), preferFinancial: true);
    }
    return merged.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<Quotation?> loadClientQuotation(Client client) async {
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    final alt = ClientService.normalizeUnitNumber(client.id);
    Quotation? best;
    if (!kIsWeb) {
      try { best = await QuotationDbService.instance.getQuotationByProjectIdOrUnit(client.unitNumber, altUnit: client.id, clientPhone: client.phoneNumber); } catch (_) {}
    }
    try {
      final hits = (await WebQuotationCacheHelper.loadAll()).where((q) {
        final u = ClientService.normalizeUnitNumber(q.unitNumber);
        return (norm.isNotEmpty && u == norm) || (alt.isNotEmpty && u == alt);
      }).toList()..sort((a, b) => b.items.length.compareTo(a.items.length));
      if (hits.isNotEmpty && (best == null || hits.first.items.length > best.items.length)) best = hits.first;
    } catch (_) {}
    if (best != null && best.items.isNotEmpty) return best;
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      for (final cid in {ClientSitePhotosCloudHelper.cleanDocId(client.unitNumber), norm}) {
        try {
          final doc = await FirebaseFirestore.instance.collection('quotations').doc(cid).get().timeout(const Duration(seconds: 4));
          if (doc.exists && doc.data() != null) return Quotation.fromCloudMap(doc.data()!);
        } catch (_) {}
      }
    }
    return best;
  }

  static Future<List<Map<String, dynamic>>> loadAttachedRoomPhotos(String unitNumber) =>
      GalleryLocalCacheHelper.readList(roomLinkKey(unitNumber));

  static Future<void> flushPending(Client client) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    final pending = await GalleryLocalCacheHelper.readList(_pendingKey);
    if (pending.isEmpty) return;
    final left = <Map<String, dynamic>>[];
    for (final row in pending) {
      if (row['clientId'] == client.id || row['unitNumber'] == ClientService.normalizeUnitNumber(client.unitNumber)) {
        final existing = await loadAttachedRoomPhotos(client.unitNumber);
        if (await ClientSitePhotosCloudHelper.pushRoomPhoto(client, row, existing.map(toRef).toList())) continue;
      }
      left.add(row);
    }
    await GalleryLocalCacheHelper.writeListSafe(_pendingKey, left);
  }

  static Future<void> attachPhotoToSiteRoom({required Client client, GalleryPhotoItem? photo, String rawSource = '', required String roomName, required double width, required double length, required String unitLabel, double rate = 0, required double amount, int? roomEntryIndex, List<GalleryRoomDesignLine> designs = const [], String? entryId, String boardName = ''}) async {
    final normUnit = ClientService.normalizeUnitNumber(client.unitNumber);
    final eid = (entryId ?? '').trim().isNotEmpty ? entryId!.trim() : 'site_${DateTime.now().microsecondsSinceEpoch}_${++_seq}';
    final src = await GalleryImageCompressor.compressDataUriString(rawSource.isNotEmpty ? rawSource : (photo?.source ?? ''));
    final record = {'entryId': eid, 'photoId': src.isNotEmpty ? 'sf_$eid' : '', 'originGalleryPhotoId': photo?.id ?? '', 'clientId': client.id, 'unitNumber': normUnit, 'clientName': client.clientName, 'roomName': roomName, 'roomEntryIndex': roomEntryIndex, 'width': width, 'length': length, 'unit': unitLabel, 'rate': rate, 'amount': amount, 'boardName': boardName.isNotEmpty ? boardName : (photo?.boardName ?? ''), 'designs': designs.map((d) => d.toMap()).toList(), 'source': src, 'attachedAt': DateTime.now().toIso8601String()};
    final existing = await loadAttachedRoomPhotos(normUnit);
    final hasMatch = (entryId ?? '').trim().isNotEmpty && existing.any((r) => (r['entryId'] ?? '') == eid);
    final updated = hasMatch ? existing.map((r) => (r['entryId'] ?? '') == eid ? record : r).toList() : [record, ...existing];
    await GalleryLocalCacheHelper.writeListSafe(roomLinkKey(normUnit), updated);
    if (!await ClientSitePhotosCloudHelper.pushRoomPhoto(client, record, updated.map(toRef).toList())) await GalleryLocalCacheHelper.writeListSafe(_pendingKey, [record, ...(await GalleryLocalCacheHelper.readList(_pendingKey)).where((r) => r['entryId'] != eid)]);
    ClientSitePhotosService.notifyChanged();
  }
}
