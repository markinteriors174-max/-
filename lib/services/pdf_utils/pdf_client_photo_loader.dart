import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import '../../models/client_model.dart';
import '../../screens/clients/helpers/client_profile_photo_lookup_helper.dart';
import '../../screens/clients/helpers/client_site_photo_entry.dart';
import '../../screens/clients/helpers/client_site_photos_cloud_helper.dart';
import '../../screens/home/gallery/gallery_site_link_service.dart';
import '../client_service.dart';
import '../offline_firestore_guard.dart';
import 'pdf_asset_cache_helper.dart';

class PdfClientPhotoItem {
  final pw.MemoryImage image;
  final String caption;
  const PdfClientPhotoItem({required this.image, required this.caption});
}

class PdfClientPhotoBundle {
  final pw.MemoryImage? profilePhoto;
  final List<PdfClientPhotoItem> sitePhotos;
  const PdfClientPhotoBundle({this.profilePhoto, this.sitePhotos = const []});
}

class PdfClientPhotoLoader {
  static Future<Uint8List?> _normalizeForPdf(Uint8List raw) async {
    if (raw.isEmpty) return null;
    try {
      final codec = await ui.instantiateImageCodec(raw);
      final frame = await codec.getNextFrame();
      return (await frame.image.toByteData(format: ui.ImageByteFormat.png))?.buffer.asUint8List();
    } catch (_) {
      final isJpg = raw.length >= 2 && raw[0] == 0xFF && raw[1] == 0xD8;
      final isPng = raw.length >= 4 && raw[0] == 0x89 && raw[1] == 0x50 && raw[2] == 0x4E && raw[3] == 0x47;
      return (isJpg || isPng) ? raw : null;
    }
  }

  static Future<pw.MemoryImage?> _decodeSource(String source) async {
    final s = source.trim();
    if (s.isEmpty || s.startsWith('blob:')) return null;
    try {
      if (s.startsWith('assets/')) return await PdfAssetCacheHelper.loadMemoryImage(s);
      if (s.startsWith('data:image') && s.contains(',')) {
        final safe = await _normalizeForPdf(base64Decode(s.substring(s.indexOf(',') + 1)));
        return safe == null ? null : pw.MemoryImage(safe);
      }
      if ((s.startsWith('http://') || s.startsWith('https://')) && OfflineFirestoreGuard.isOnline) {
        final resp = await http.get(Uri.parse(s)).timeout(const Duration(seconds: 4));
        if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
          final safe = await _normalizeForPdf(Uint8List.fromList(resp.bodyBytes));
          return safe == null ? null : pw.MemoryImage(safe);
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<PdfClientPhotoBundle> resolveForQuotation({required String unitNumber, String clientPhone = '', String? clientPhotoSource, List<String> extraPhotoSources = const []}) async {
    final hidden = await ClientProfilePhotoLookupHelper.loadHiddenKeys(unitNumber);
    final rawProfile = await ClientProfilePhotoLookupHelper.resolveProfilePhoto(unitNumber: unitNumber, clientPhone: clientPhone, clientSelfie: clientPhotoSource ?? '');
    final profileImg = (rawProfile.isNotEmpty && !hidden.contains(rawProfile)) ? await _decodeSource(rawProfile) : null;
    final seen = <String>{if (rawProfile.isNotEmpty) rawProfile};
    final List<PdfClientPhotoItem> siteItems = [];
    Future<void> tryAddEntry(String src, String caption) async {
      if (siteItems.length >= 4 || src.isEmpty || src.startsWith('blob:') || hidden.contains(src) || !seen.add(src)) return;
      final img = await _decodeSource(src);
      if (img != null) siteItems.add(PdfClientPhotoItem(image: img, caption: caption));
    }

    final localRows = await GallerySiteLinkService.loadAttachedRoomPhotos(unitNumber);
    final cloudClient = Client(id: ClientSitePhotosCloudHelper.cleanDocId(unitNumber), clientName: '', phoneNumber: clientPhone, siteLocation: '', unitNumber: unitNumber, clientSelfie: rawProfile, totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    final cloudRows = (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) ? await ClientSitePhotosCloudHelper.fetchCloudRoomPhotos(cloudClient) : const <Map<String, dynamic>>[];
    for (final m in [...localRows, ...cloudRows]) {
      final e = ClientSitePhotoEntry.fromMap(m);
      await tryAddEntry(e.source, [e.roomName, if (e.rateText.isNotEmpty) e.rateText, if (e.priceText.isNotEmpty) e.priceText].join(' • '));
    }
    for (final s in extraPhotoSources) { await tryAddEntry(s, 'Site Photo'); }
    if (siteItems.length < 4 && Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        for (final url in await ClientService.instance.fetchProjectPhotos(unitNumber)) { await tryAddEntry(url, 'Site Progress Photo'); }
      } catch (_) {}
    }
    return PdfClientPhotoBundle(profilePhoto: profileImg, sitePhotos: siteItems);
  }
}
