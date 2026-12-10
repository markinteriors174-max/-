import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_image_exporter.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_photo_item.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_share_action.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_storage_helper.dart';
import 'package:pcm_wayanad/services/site_folder_merge_helper.dart';
import 'package:pcm_wayanad/services/web_quotation_cache_helper.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Gallery Share picks Site Folder client, saved room & price, attaches photo, and renders PNG', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final client = Client(id: 'PCM-20261210-7777', clientName: 'Akhil T, V', phoneNumber: '9383406185', siteLocation: 'Kalpetta', unitNumber: '# PCM-20261210-7777', clientSelfie: '', totalContractAmount: 13500.0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    await SiteFolderMergeHelper.saveCachedClients([client]);
    final quota = Quotation(
      unitNumber: '# PCM-20261210-7777',
      clientName: 'Akhil T, V',
      clientPhone: '9383406185',
      clientLocation: 'Kalpetta',
      date: '10-12-2026',
      totalAmount: 13500.0,
      paidAmount: 0,
      balanceAmount: 13500.0,
      items: [
        QuotationItem(roomName: 'Passage', ceilingType: 'Plain Design', unit: 'Meter', length: 2.5, width: 1.8, height: 0, quantity: 1, area: 4.5, rate: 1111, amount: 5000.0, roomNumber: '1'),
        QuotationItem(roomName: 'Common Bathroom', ceilingType: 'Plain Design', unit: 'Meter', length: 3.0, width: 2.0, height: 0, quantity: 1, area: 6.0, rate: 1416, amount: 8500.0, roomNumber: '2'),
      ],
    );
    await WebQuotationCacheHelper.upsert(quota);

    final photo = await GalleryStorageHelper.saveUpload(roomName: 'Living Room', widthM: 4.0, lengthM: 3.0, boardName: 'Gyproc', imageBytes: _samplePng);
    late GalleryPhotoItem targetPhoto = photo;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (ctx) => ElevatedButton(onPressed: () => GalleryShareAction.run(ctx, targetPhoto), child: const Text('SHARE_NOW')))),
    ));

    await tester.tap(find.text('SHARE_NOW'));
    await tester.pumpAndSettle();
    expect(find.text('Share Photo to Site Client'), findsOneWidget);
    expect(find.text('Akhil T, V'), findsOneWidget);

    await tester.tap(find.text('Akhil T, V'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Room 2 - Common Bathroom'), findsOneWidget);
    expect(find.textContaining('8,500.00'), findsOneWidget);

    await tester.tap(find.textContaining('Room 2 - Common Bathroom'));
    await tester.pumpAndSettle();

    final attached = await GallerySiteLinkService.loadAttachedRoomPhotos('# PCM-20261210-7777');
    expect(attached.length, equals(1));
    expect(attached.first['roomName'], equals('Room 2 - Common Bathroom'));
    expect((attached.first['amount'] as num).toDouble(), equals(8500.0));
  });

  testWidgets('GalleryImageExporter renders valid annotated PNG with room, size, price, client, and PCM watermarks', (tester) async {
    final source = 'data:image/png;base64,${base64Encode(_samplePng)}';
    final out = await tester.runAsync(() => GalleryImageExporter.renderAnnotatedPng(
          source: source,
          roomName: 'Room 2 - Common Bathroom',
          width: 2.0,
          length: 3.0,
          unitLabel: 'm',
          amount: 8500.0,
          clientName: 'Akhil T, V',
          boardName: 'Gyproc MR',
        ));
    expect(out, isNotNull);
    expect(out!.length, greaterThan(100));
    expect(out.sublist(0, 4), equals([0x89, 0x50, 0x4E, 0x47]));
  });
}
