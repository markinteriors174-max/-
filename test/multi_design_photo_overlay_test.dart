import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/screens/clients/widgets/client_site_photos_viewer.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_image_exporter.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_photo_item.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_entry_picker.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_grouping_helper.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/services/web_quotation_cache_helper.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Multi-design room groups Plain, Cove, Center on one photo with combined Total Amount', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final client = Client(id: 'PCM-20261210-9999', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Wayanad', unitNumber: '# PCM-20261210-9999', clientSelfie: '', totalContractAmount: 15500, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    final items = [
      QuotationItem(roomName: 'Living Hall', ceilingType: 'Plain Design', unit: 'Meter', length: 5.0, width: 4.0, height: 0, quantity: 1, area: 20, rate: 450, amount: 9000, roomNumber: '1'),
      QuotationItem(roomName: 'Living Hall', ceilingType: 'Cove Design', unit: 'Meter', length: 18.0, width: 1.0, height: 0, quantity: 1, area: 18, rate: 250, amount: 4000, roomNumber: '1', hasCove: true, coveRft: 18),
      QuotationItem(roomName: 'Living Hall', ceilingType: 'Center Design', unit: 'Meter', length: 2.0, width: 1.5, height: 0, quantity: 1, area: 3, rate: 833, amount: 2500, roomNumber: '1', hasCentralDesign: true, centralArea: 12),
    ];
    await WebQuotationCacheHelper.upsert(Quotation(unitNumber: client.unitNumber, clientName: client.clientName, clientPhone: client.phoneNumber, clientLocation: client.siteLocation, date: '10-12-2026', totalAmount: 15500, paidAmount: 0, balanceAmount: 15500, items: items));

    final groups = GroupedRoomWork.groupItems(items);
    expect(groups.length, equals(1));
    expect(groups.first.totalAmount, equals(15500));
    expect(groups.first.designs.map((d) => d.label), containsAll(['Plain Ceiling', 'Cove Design', 'Center Design']));

    final photo = GalleryPhotoItem(id: 'gal_multi', title: 'Living Hall', category: 'Living Hall', source: 'data:image/png;base64,${base64Encode(_samplePng)}', roomName: 'Living Hall', widthM: 4, lengthM: 5, boardName: 'Gyproc');
    GalleryRoomTarget? picked;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (ctx) => ElevatedButton(onPressed: () async {
      picked = await showDialog<GalleryRoomTarget>(context: ctx, builder: (_) => GalleryRoomEntryPicker(client: client, photo: photo));
    }, child: const Text('PICK'))))));
    await tester.tap(find.text('PICK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Room 1 - Living Hall'));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: client, photo: photo, roomName: picked!.roomName, width: picked!.width, length: picked!.length, unitLabel: picked!.unitLabel, amount: picked!.amount, designs: picked!.designs);

    await tester.pumpWidget(MaterialApp(home: SizedBox(width: 340, child: ClientSitePhotosViewer(client: client))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Plain Ceiling'), findsOneWidget);
    expect(find.textContaining('Cove Design'), findsOneWidget);
    expect(find.textContaining('Center Design'), findsOneWidget);
    expect(find.textContaining('Total: ₹15,500.00'), findsOneWidget);

    final png = await tester.runAsync(() => GalleryImageExporter.renderAnnotatedPng(source: photo.source, roomName: picked!.roomName, width: picked!.width, length: picked!.length, unitLabel: picked!.unitLabel, amount: picked!.amount, clientName: client.clientName, boardName: photo.boardName, designs: picked!.designs));
    expect(png!.sublist(0, 4), equals([0x89, 0x50, 0x4E, 0x47]));
  });
}
