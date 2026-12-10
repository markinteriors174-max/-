import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_data_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_image_compressor.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_local_cache_helper.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_storage_helper.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

Future<Uint8List> _makeLargeNoisyPng() async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec, const Rect.fromLTWH(0, 0, 960, 960));
  for (int i = 0; i < 48; i++) {
    canvas.drawCircle(Offset((i * 53) % 900.0, (i * 97) % 900.0), 40, Paint()..color = Color.fromARGB(255, (i * 37) % 255, (i * 71) % 255, (i * 113) % 255));
  }
  final img = await rec.endRecording().toImage(960, 960);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  return bd!.buffer.asUint8List();
}

void main() {
  testWidgets('GalleryImageCompressor compresses large photos below Firestore limit and avoids blob URLs', (tester) async {
    final big = await tester.runAsync(_makeLargeNoisyPng);
    final uri = await tester.runAsync(() => GalleryImageCompressor.compressToDataUri(big!));
    expect(uri, isNotNull);
    expect(uri!.startsWith('data:image/'), isTrue);
    expect(uri.startsWith('blob:'), isFalse);
    expect(uri.length, lessThan(450 * 1024));
  });

  test('Uploaded gallery photos and Anagha client room photos persist in local cache and rehydrate from cloud docs', () async {
    SharedPreferences.setMockInitialValues({});
    final saved = await GalleryStorageHelper.saveUpload(roomName: 'Master Bedroom', widthM: 4.2, lengthM: 3.6, boardName: 'Gyproc Plain', imageBytes: _samplePng);
    expect(saved.source.startsWith('data:image/png;base64,'), isTrue);

    final reloaded = await GalleryDataService.loadUploadedPhotos();
    expect(reloaded.length, equals(1));
    expect(reloaded.first.roomName, equals('Master Bedroom'));

    final cloudDoc = saved.toMap();
    SharedPreferences.setMockInitialValues({});
    expect(await GalleryStorageHelper.loadLocalUploads(), isEmpty);
    final rehydrated = await GalleryDataService.loadUploadedPhotos(galleryDocs: [cloudDoc]);
    expect(rehydrated.length, equals(1));
    expect((await GalleryStorageHelper.loadLocalUploads()).length, equals(1));

    final anagha = Client(id: 'PCM-CLIENT_SESSION_959781593-V1', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Kalpetta', unitNumber: '# PCM-CLIENT_SESSION_959781593-V1', clientSelfie: '', totalContractAmount: 12000, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: anagha, photo: saved, roomName: 'Room 1 - Master Bedroom', width: 4.2, length: 3.6, unitLabel: 'm', amount: 12000);
    final sitePhotos = await ClientSitePhotosService.loadPhotosForClient(anagha);
    expect(sitePhotos.length, equals(1));
    expect(sitePhotos.first.amount, equals(12000));
    expect(await GalleryLocalCacheHelper.readList(GallerySiteLinkService.roomLinkKey(anagha.unitNumber)), isNotEmpty);

    await ClientSitePhotosService.removeAttachedPhoto(anagha, sitePhotos.first);
    expect(await ClientSitePhotosService.loadAttachedCount(anagha), equals(0));
  });
}
