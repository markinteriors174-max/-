import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/providers/navigation_provider.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photo_entry.dart';
import 'package:pcm_wayanad/screens/clients/helpers/site_folder_calculator_bridge.dart';
import 'package:pcm_wayanad/screens/clients/widgets/client_site_photo_card.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_image_exporter.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_photo_item.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_design_line.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_tile_widget.dart';
import 'package:pcm_wayanad/screens/home/gallery/photo_gallery_viewer_screen.dart';
import 'package:pcm_wayanad/screens/clients/widgets/project_hub/project_hub_photo_tile.dart';
import 'package:pcm_wayanad/screens/home/profile_page.dart';
import 'package:pcm_wayanad/screens/home/widgets/admin_home_screen.dart';
import 'package:pcm_wayanad/services/pcm_photo_branding_service.dart';
import 'package:pcm_wayanad/widgets/brand_logo_overlay_widget.dart';
import 'package:pcm_wayanad/widgets/promo_banner_carousel_widget.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Exact YT/FB/IG URLs, QR Code & Phone render across Home, Gallery, Site photos & PNG export with 0px overflow', (tester) async {
    SharedPreferences.setMockInitialValues({'company_phone': '9383406185', 'social_youtube_url': 'https://www.youtube.com/@Perimeteceilingmasters', 'social_facebook_url': 'https://facebook.com', 'social_instagram_url': 'https://instagram.com/PREMIUMCEILINGMASTERS'});
    final loaded = await tester.runAsync(() => PcmPhotoBrandingService.ensureLoaded());
    expect(loaded!.youtubeUrl, equals(PcmPhotoBrandingData.defaultYoutube));
    expect(loaded.facebookUrl, equals(PcmPhotoBrandingData.defaultFacebook));
    expect(loaded.instagramUrl, equals(PcmPhotoBrandingData.defaultInstagram));
    final src = 'data:image/png;base64,${base64Encode(_samplePng)}';
    final galItem = GalleryPhotoItem(id: 'g1', title: 'Living Room', category: 'Living Room', source: src, roomName: 'Living Room', widthM: 4.0, lengthM: 5.0, boardName: 'Gyproc', rate: 75, amount: 15823);

    for (final sz in const [Size(300, 700), Size(360, 700), Size(900, 800)]) {
      tester.view.physicalSize = sz;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(ChangeNotifierProvider(create: (_) => NavigationProvider(), child: const MaterialApp(home: AdminHomeScreen())));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    expect(find.byType(QrImageView), findsWidgets);
    expect(find.text('9383406185'), findsWidgets);
    expect(find.textContaining('https://www.youtube.com/@PerimeteCeilingmasters'), findsWidgets);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 240, height: 220, child: BrandLogoOverlayWidget(child: Container(color: Colors.brown)))))));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('https://www.youtube.com/@PerimeteCeilingmasters'), findsOneWidget);
    expect(find.text('https://www.facebook.com/share/1A8m5yFFt6/'), findsOneWidget);
    expect(find.text('https://www.instagram.com/premiumceilingmasters?avpt=bXd6c3dpNGpnamZn'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 170, height: 190, child: GalleryTileWidget(item: galItem, onTap: () {}))))));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('@₹75'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: PhotoGalleryViewerScreen(photos: [galItem], initialIndex: 0)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Rate: ₹75/sq.ft'), findsOneWidget);
    expect(find.text('https://www.facebook.com/share/1A8m5yFFt6/'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SizedBox(width: 300, height: 240, child: ProjectHubPhotoTile(url: src, onTap: () {})))));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(QrImageView), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox(width: 300, child: PromoBannerCarouselWidget(isAdminMode: false)))));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(QrImageView), findsWidgets);

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('markinteriors174@gmail.com'), findsOneWidget);

    final siteEntry = ClientSitePhotoEntry(photoId: 'sf_1', source: src, roomName: 'Room 1 - Living Room', width: 4.0, length: 5.0, unitLabel: 'm', rate: 75, amount: 15822.95, boardName: 'Gyproc', designs: const [GalleryRoomDesignLine(label: 'Plain Ceiling', rate: 75)]);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SizedBox(width: 300, height: 360, child: ClientSitePhotoCard(entry: siteEntry, onTapPreview: () {}, onEditEntry: () {})))));
    await tester.pump();
    expect(tester.takeException(), isNull);

    final client = Client(id: 'c1', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Wayanad', unitNumber: '# PCM-20261210-1010', clientSelfie: '', totalContractAmount: 15822.95, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    final builtQ = await tester.runAsync(() => SiteFolderCalculatorBridge.buildEditableQuotation(client, siteEntry));
    expect(builtQ!.items.first.amount, equals(15822.95));

    final png = await tester.runAsync(() => GalleryImageExporter.renderAnnotatedPng(source: src, roomName: 'Room 1 - Living Room', width: 4.0, length: 5.0, unitLabel: 'm', rate: 75, amount: 15822.95, boardName: 'Gyproc'));
    expect(png!.sublist(0, 4), equals([0x89, 0x50, 0x4E, 0x47]));
  });
}
