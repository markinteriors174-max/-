import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/clients/widgets/site_folder_items_section.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_design_line.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';

void main() {
  testWidgets('SiteFolderItemsSection allows 45+ unlimited items without overwriting and updates bottom Combined Total on add & delete', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final client = Client(id: 'PCM-20261210-4444', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Kalpetta', unitNumber: '# PCM-20261210-4444', clientSelfie: '', totalContractAmount: 45000, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());

    for (int i = 1; i <= 45; i++) {
      await GallerySiteLinkService.attachPhotoToSiteRoom(
        client: client,
        roomName: i <= 15 ? 'Living Hall' : 'Room $i',
        width: 3.0,
        length: 4.0,
        unitLabel: 'm',
        amount: 1000.0,
        designs: [GalleryRoomDesignLine(label: i % 3 == 0 ? 'Center Design' : (i % 2 == 0 ? 'Cove Design' : 'Plain Ceiling'))],
      );
    }

    final loaded = await ClientSitePhotosService.loadPhotosForClient(client);
    expect(loaded.length, equals(45));
    expect(ClientSitePhotosService.computeTotal(loaded), equals(45000.0));

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SizedBox(width: 320, child: SiteFolderItemsSection(client: client))))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('SITE WORK & PHOTO LIST (45)'), findsOneWidget);
    expect(find.text('COMBINED TOTAL (45)'), findsOneWidget);
    expect(find.text('₹45,000.00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('SITE WORK & PHOTO LIST (44)'), findsOneWidget);
    expect(find.text('COMBINED TOTAL (44)'), findsOneWidget);
    expect(find.text('₹44,000.00'), findsOneWidget);
  });
}
