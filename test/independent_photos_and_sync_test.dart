import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/clients/helpers/site_folder_photo_sync_helper.dart';
import 'package:pcm_wayanad/screens/clients/widgets/client_site_photos_viewer.dart';
import 'package:pcm_wayanad/screens/clients/widgets/site_folder_items_section.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_data_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_image_exporter.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_design_line.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_storage_helper.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  test('Site Folder photos and Photo Gallery photos have independent delete lifecycles and sync live on quotation edits', () async {
    SharedPreferences.setMockInitialValues({});
    final galPhoto = await GalleryStorageHelper.saveUpload(roomName: 'Living Room', widthM: 4.0, lengthM: 3.0, boardName: 'Gyproc', imageBytes: _samplePng);
    final client = Client(id: 'PCM-20261210-1212', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Kalpetta', unitNumber: '# PCM-20261210-1212', clientSelfie: '', totalContractAmount: 9100, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());

    await GallerySiteLinkService.attachPhotoToSiteRoom(
      client: client, photo: galPhoto, roomName: 'Room 1 - Living Room', width: 4.0, length: 3.0, unitLabel: 'm', rate: 70, amount: 9041.68,
      designs: const [GalleryRoomDesignLine(label: 'Plain Ceiling', rate: 70)],
    );

    final updatedQ = Quotation(
      unitNumber: client.unitNumber, clientName: client.clientName, clientPhone: client.phoneNumber, clientLocation: client.siteLocation,
      date: '10-12-2026', totalAmount: 14500, paidAmount: 0, balanceAmount: 14500,
      items: [QuotationItem(roomName: 'Living Room', ceilingType: 'Plain Design', unit: 'Meter', length: 5.0, width: 4.0, height: 0, quantity: 1, area: 20, rate: 70, amount: 14500, roomNumber: '1', hasCove: true, coveRate: 50)],
    );
    await SiteFolderPhotoSyncHelper.syncLinkedPhotosFromQuotation(updatedQ);

    final syncedSite = await ClientSitePhotosService.loadPhotosForClient(client);
    expect(syncedSite.length, equals(1));
    expect(syncedSite.first.rate, equals(70));
    expect(syncedSite.first.amount, equals(14500));
    expect(syncedSite.first.length, equals(5.0));
    expect(syncedSite.first.source, isNotEmpty);
    expect(syncedSite.first.designs.map((d) => d.label), containsAll(['Plain Ceiling', 'Cove Design']));

    await ClientSitePhotosService.removeAttachedPhoto(client, syncedSite.first);
    expect(await ClientSitePhotosService.loadPhotosForClient(client), isEmpty);
    expect((await GalleryDataService.loadUploadedPhotos()).length, equals(1));

    await GallerySiteLinkService.attachPhotoToSiteRoom(client: client, photo: galPhoto, roomName: 'Room 1 - Living Room', width: 5.0, length: 4.0, unitLabel: 'm', rate: 70, amount: 14500);
    await GalleryStorageHelper.deletePhoto(galPhoto);
    expect(await GalleryDataService.loadUploadedPhotos(), isEmpty);
    expect((await ClientSitePhotosService.loadPhotosForClient(client)).length, equals(1));
  });

  testWidgets('Site Folder card list, ClientSitePhotosViewer, and PNG export render Rate ₹70 + Share/Delete with 0px overflow at 300px', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final galPhoto = await GalleryStorageHelper.saveUpload(roomName: 'Bedroom', widthM: 3.0, lengthM: 4.0, boardName: 'JK', imageBytes: _samplePng);
    final client = Client(id: 'PCM-20261210-3434', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Wayanad', unitNumber: '# PCM-20261210-3434', clientSelfie: '', totalContractAmount: 9042, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: client, photo: galPhoto, roomName: 'Room 1 - Bedroom', width: 3.0, length: 4.0, unitLabel: 'm', rate: 70, amount: 9042, designs: const [GalleryRoomDesignLine(label: 'Plain Ceiling', rate: 70)]);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SizedBox(width: 300, child: SiteFolderItemsSection(client: client))))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Rate: ₹70'), findsOneWidget);
    expect(find.byIcon(Icons.share), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: SizedBox(width: 300, child: ClientSitePhotosViewer(client: client))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Rate: ₹70'), findsOneWidget);
    expect(find.textContaining('Total: ₹9,042.00'), findsOneWidget);

    final png = await tester.runAsync(() => GalleryImageExporter.renderAnnotatedPng(source: galPhoto.source, roomName: 'Room 1 - Bedroom', width: 3.0, length: 4.0, unitLabel: 'm', rate: 70, amount: 9042, clientName: 'ANAGHA', designs: const [GalleryRoomDesignLine(label: 'Plain Ceiling', rate: 70)]));
    expect(png!.sublist(0, 4), equals([0x89, 0x50, 0x4E, 0x47]));
  });
}
