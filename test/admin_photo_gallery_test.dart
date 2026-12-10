import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/providers/navigation_provider.dart';
import 'package:pcm_wayanad/screens/calculator/brands/ceiling_board_brands.dart';
import 'package:pcm_wayanad/screens/calculator/helpers/room_selector_helper.dart';
import 'package:pcm_wayanad/screens/home/gallery/admin_photo_gallery_screen.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_catalog_options.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_data_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_image_widget.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_photo_item.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_photos_screen.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_storage_helper.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_tile_widget.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_upload_dialog.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_watermark_overlay.dart';
import 'package:pcm_wayanad/screens/home/gallery/photo_gallery_viewer_screen.dart';
import 'package:pcm_wayanad/screens/home/widgets/admin_home_screen.dart';
import 'package:pcm_wayanad/screens/home/widgets/home_screen_admin_hub.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_asset_cache_helper.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('AdminHomeScreen and AdminDashboardScreen place Photo Gallery next to Promo card cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 680);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await GalleryStorageHelper.saveUpload(roomName: 'Living Room', widthM: 5.0, lengthM: 4.0, boardName: 'Gyproc', imageBytes: _samplePng);
    await tester.pumpWidget(ChangeNotifierProvider(create: (_) => NavigationProvider(), child: const MaterialApp(home: AdminHomeScreen())));
    await tester.pump();
    expect(find.text('PHOTO GALLERY'), findsOneWidget);
    expect(find.text('Luxury Gypsum False Ceiling'), findsOneWidget);

    await tester.tap(find.text('PHOTO GALLERY'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminPhotoGalleryScreen), findsOneWidget);
    expect(find.textContaining('5.0×4.0m • Gyproc'), findsOneWidget);

    await tester.tap(find.byType(GalleryTileWidget).first);
    await tester.pumpAndSettle();
    expect(find.byType(PhotoGalleryViewerScreen), findsOneWidget);
    expect(find.byType(GalleryWatermarkOverlay), findsOneWidget);
    expect(find.text('MS PHOTOGRAPHY'), findsNothing);

    await tester.pumpWidget(ChangeNotifierProvider(create: (_) => NavigationProvider(), child: MaterialApp(key: UniqueKey(), home: const AdminDashboardScreen())));
    await tester.pump();
    expect(find.text('Banner Ads & Offers'), findsOneWidget);
    expect(find.text('Photo Gallery'), findsOneWidget);
  });

  testWidgets('Gallery excludes assets, links rooms & boards, adds room, and deletes uploaded photos only', (tester) async {
    SharedPreferences.setMockInitialValues({});
    expect(GalleryCatalogOptions.roomNames, containsAll(RoomSelectorHelper.masterRoomOptions));
    expect(GalleryCatalogOptions.boardNames, containsAll(CeilingBoardBrands.brands));

    final addedRoom = await GalleryCatalogOptions.addCustomRoom('Guest Sky Lounge');
    expect(addedRoom, equals('Guest Sky Lounge'));
    final saved = await GalleryStorageHelper.saveUpload(roomName: 'Pooja Room', widthM: 3.5, lengthM: 2.5, boardName: 'JK', imageBytes: _samplePng);

    final loaded = await GalleryDataService.loadUploadedPhotos();
    expect(loaded.length, equals(1));
    expect(loaded.every((p) => !p.isAsset && !p.source.startsWith('assets/')), isTrue);

    await GalleryStorageHelper.deletePhoto(const GalleryPhotoItem(id: 'asset_hero', title: 'Hero', category: 'Portfolio', source: 'assets/images/hero.jpg', isAsset: true));
    expect((await GalleryDataService.loadUploadedPhotos()).length, equals(1));

    await tester.pumpWidget(const MaterialApp(home: GalleryRoomPhotosScreen(roomName: 'Pooja Room')));
    await tester.pumpAndSettle();
    expect(find.textContaining('3.5×2.5m'), findsOneWidget);
    expect(find.textContaining('JK'), findsOneWidget);

    await tester.tap(find.byTooltip('Add Photo'));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryUploadDialog), findsOneWidget);
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    await GalleryStorageHelper.deletePhoto(saved);
    expect(await GalleryDataService.loadUploadedPhotos(), isEmpty);
  });

  testWidgets('GalleryImageWidget handles blob and invalid asset checks safely with zero 404s', (tester) async {
    PdfAssetCacheHelper.clearCacheForTesting();
    expect(await PdfAssetCacheHelper.resolveExistingAssetPath(['assets/images/does_not_exist.png']), isNull);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox(width: 100, height: 100, child: GalleryImageWidget(source: 'blob:http://localhost/invalid')))));
    expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
  });
}
