import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_local_cache_helper.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_photo_item.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_storage_helper.dart';
import 'package:pcm_wayanad/screens/home/gallery/public_gallery_sync_helper.dart';
import 'package:pcm_wayanad/screens/website/widgets/website_gallery.dart';
import 'package:pcm_wayanad/services/banner_ad_service.dart';
import 'package:pcm_wayanad/services/public_ads_cloud_sync_helper.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Admin Ads & Photo Gallery sync cleanly to Public caches & WebsiteGallery with 0px overflow & independent delete', (tester) async {
    SharedPreferences.setMockInitialValues({});
    PublicGallerySyncHelper.latestCached = const [];
    await BannerAdService.instance.addBanner(const BannerAdItem(id: 'ad_live_1', mediaType: 'image', mediaUrl: 'data:image/png;base64,abc', discountPercent: 25, title: 'Onam Ceiling Offer', subtitle: 'Gyproc + Profile LED', isActive: true));
    final ads = await PublicAdsCloudSyncHelper.loadCachedAds();
    expect(ads.any((a) => a['id'] == 'ad_live_1' && a['title'] == 'Onam Ceiling Offer'), isTrue);

    final galItem = await GalleryStorageHelper.saveUpload(roomName: 'Living Room', widthM: 4.0, lengthM: 3.0, boardName: 'Gyproc Plain', imageBytes: _samplePng, rate: 80, amount: 9600);
    final pubRows = await GalleryLocalCacheHelper.readList(PublicGallerySyncHelper.cacheKey);
    expect(pubRows.any((r) => r['id'] == galItem.id && !r.containsKey('clientPhone') && !r.containsKey('totalContractAmount') && !r.containsKey('amount')), isTrue);
    expect(PublicGallerySyncHelper.isDisallowedPublic(const GalleryPhotoItem(id: 'profile_1', title: 'Profile', category: 'Site', roomName: 'Profile / Site Photo', source: 'data:image/png;base64,x')), isTrue);

    final client = Client(id: 'c_1', clientName: 'Test Client', phoneNumber: '9847000001', siteLocation: 'Kalpetta', unitNumber: '# PCM-77', clientSelfie: '', totalContractAmount: 50000, advanceReceived: 10000, totalLaborCost: 5000, createdAt: DateTime.now());
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: client, photo: galItem, roomName: 'Living Room', width: 4, length: 3, unitLabel: 'm', amount: 9600);
    await GalleryStorageHelper.deletePhoto(galItem);
    expect((await GalleryLocalCacheHelper.readList(PublicGallerySyncHelper.cacheKey)).any((r) => r['id'] == galItem.id), isFalse);
    final siteEntries = await ClientSitePhotosService.loadPhotosForClient(client);
    expect(siteEntries.length, equals(1));
    await ClientSitePhotosService.removeAttachedPhoto(client, siteEntries.first);
    expect((await ClientSitePhotosService.loadPhotosForClient(client)), isEmpty);

    await GalleryStorageHelper.saveUpload(roomName: 'Dining Hall', widthM: 5.0, lengthM: 4.0, boardName: 'Saint-Gobain', imageBytes: _samplePng);
    expect((await GalleryLocalCacheHelper.readList(PublicGallerySyncHelper.cacheKey)).any((r) => r['roomName'] == 'Dining Hall'), isTrue);
    for (final sz in const [Size(300, 760), Size(360, 760), Size(900, 800)]) {
      tester.view.physicalSize = sz;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: WebsiteGallery()))));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    expect(find.text('Dining Hall'), findsOneWidget);
  });
}
