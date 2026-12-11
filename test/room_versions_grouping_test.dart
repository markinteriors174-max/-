import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photo_group_helper.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/clients/widgets/client_site_photos_viewer.dart';
import 'package:pcm_wayanad/screens/clients/widgets/site_folder_items_section.dart';
import 'package:pcm_wayanad/screens/clients/widgets/site_folder_room_versions_screen.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Duplicate Room 1 - Living Room rows never stack into 31,645.90 and each room opens only its own versions', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final src = 'data:image/png;base64,${base64Encode(_samplePng)}';
    final livingClient = Client(id: 'PCM-DUP-1', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Wayanad', unitNumber: '# PCM-DUP-1', clientSelfie: '', totalContractAmount: 15822.95, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: livingClient, rawSource: src, roomName: 'Room 1 - Living Room', width: 4.5, length: 4.2, unitLabel: 'm', rate: 75, amount: 15822.95);
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: livingClient, rawSource: '', roomName: 'Living Room', width: 4.5, length: 4.2, unitLabel: 'm', rate: 75, amount: 15822.95);

    final livingGroups = ClientSitePhotoGroupHelper.groupByRoom(await ClientSitePhotosService.loadPhotosForClient(livingClient));
    expect(livingGroups.length, equals(1));
    expect(ClientSitePhotoGroupHelper.computeFrontTotal(livingGroups), closeTo(15822.95, 0.01));

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SizedBox(width: 340, child: SiteFolderItemsSection(client: livingClient))))));
    await tester.pumpAndSettle();
    expect(find.text('ROOM TOTAL'), findsOneWidget);
    expect(find.text('₹15,822.95'), findsNWidgets(2));
    expect(find.text('₹31,645.90'), findsNothing);

    final multiClient = Client(id: 'PCM-20261210-8080', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Wayanad', unitNumber: '# PCM-20261210-8080', clientSelfie: '', totalContractAmount: 20000, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    for (final amt in [5000.0, 6500.0, 8000.0]) {
      await GallerySiteLinkService.attachPhotoToSiteRoom(client: multiClient, rawSource: src, roomName: 'Bedroom', width: 3.5, length: 4.0, unitLabel: 'm', rate: 70, amount: amt);
    }
    for (final amt in [9000.0, 12000.0]) {
      await GallerySiteLinkService.attachPhotoToSiteRoom(client: multiClient, rawSource: src, roomName: 'Living Room', width: 5.0, length: 4.0, unitLabel: 'm', rate: 80, amount: amt);
    }
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SizedBox(width: 340, child: SiteFolderItemsSection(client: multiClient))))));
    await tester.pumpAndSettle();
    expect(find.text('SITE WORK & ROOMS (2)'), findsOneWidget);
    expect(find.text('ROOMS TOTAL (2)'), findsOneWidget);
    expect(find.text('₹20,000.00'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: SizedBox(width: 340, child: ClientSitePhotosViewer(client: multiClient))));
    await tester.pumpAndSettle();
    expect(find.text('3 Edits • Latest'), findsOneWidget);
    await tester.tap(find.text('Bedroom').last);
    await tester.pumpAndSettle();
    expect(find.byType(SiteFolderRoomVersionsScreen), findsOneWidget);
    expect(find.text('Total: ₹8,000.00'), findsOneWidget);
    expect(find.text('Living Room'), findsNothing);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();
    expect(find.text('Total: ₹8,000.00'), findsNothing);
    expect(find.text('₹6,500.00'), findsOneWidget);
  });
}
