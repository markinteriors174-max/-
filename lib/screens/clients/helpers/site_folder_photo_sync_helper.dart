import '../../../models/client_model.dart';
import '../../../models/quotation.dart';
import '../../../services/client_service.dart';
import '../../home/gallery/gallery_local_cache_helper.dart';
import '../../home/gallery/gallery_room_grouping_helper.dart';
import '../../home/gallery/gallery_site_link_service.dart';
import 'client_site_photos_cloud_helper.dart';
import 'client_site_photos_service.dart';

class SiteFolderPhotoSyncHelper {
  static String _stripPrefix(String name) =>
      name.replaceFirst(RegExp(r'^Room\s+\d+\s*-\s*', caseSensitive: false), '').trim().toLowerCase();

  static Future<void> syncLinkedPhotosFromQuotation(Quotation q) async {
    if (q.unitNumber.trim().isEmpty || q.items.isEmpty) return;
    final norm = ClientService.normalizeUnitNumber(q.unitNumber);
    final client = Client(
      id: ClientSitePhotosCloudHelper.cleanDocId(norm),
      clientName: q.clientName,
      phoneNumber: q.clientPhone,
      siteLocation: q.clientLocation,
      unitNumber: norm,
      clientSelfie: '',
      totalContractAmount: q.totalAmount,
      advanceReceived: q.paidAmount,
      totalLaborCost: 0,
      createdAt: DateTime.now(),
    );
    var existing = await GallerySiteLinkService.loadAttachedRoomPhotos(norm);
    if (existing.isEmpty) existing = await ClientSitePhotosCloudHelper.fetchCloudRoomPhotos(client);
    if (existing.isEmpty) return;

    final groups = GroupedRoomWork.groupItems(q.items);
    if (groups.isEmpty) return;

    bool changed = false;
    final updated = <Map<String, dynamic>>[];
    for (final raw in existing) {
      final row = Map<String, dynamic>.from(raw);
      final rName = (row['roomName'] ?? '').toString();
      final idx = row['roomEntryIndex'];
      final match = groups.where((g) => g.roomTitle.toLowerCase() == rName.toLowerCase()).firstOrNull ??
          groups.where((g) => _stripPrefix(g.roomTitle) == _stripPrefix(rName)).firstOrNull ??
          (idx is int ? groups.where((g) => g.firstIndex == idx).firstOrNull : null);
      if (match != null) {
        row['roomName'] = match.roomTitle;
        row['width'] = match.width;
        row['length'] = match.length;
        row['unit'] = match.unitLabel;
        row['rate'] = match.rate;
        row['amount'] = match.totalAmount;
        row['designs'] = match.designs.map((d) => d.toMap()).toList();
        row['attachedAt'] = DateTime.now().toIso8601String();
        changed = true;
      }
      updated.add(row);
    }
    if (!changed) return;
    await GalleryLocalCacheHelper.writeListSafe(GallerySiteLinkService.roomLinkKey(norm), updated);
    final refs = updated.map(GallerySiteLinkService.toRef).toList();
    for (final row in updated) {
      await ClientSitePhotosCloudHelper.pushRoomPhoto(client, row, refs);
    }
    ClientSitePhotosService.notifyChanged();
  }
}
