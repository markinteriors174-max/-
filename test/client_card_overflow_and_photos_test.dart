import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/widgets/action_buttons_bar.dart';
import 'package:pcm_wayanad/screens/clients/widgets/financial_summary_card.dart';
import 'package:pcm_wayanad/screens/clients/widgets/project_header_card.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_photo_item.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_watermark_overlay.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

Widget _cardHarness(Client client, double width) {
  final n = TextEditingController(text: client.clientName);
  final p = TextEditingController(text: client.phoneNumber);
  final l = TextEditingController(text: client.siteLocation);
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              ProjectHeaderCard(
                client: client, isEditing: false, nameController: n, phoneController: p, locationController: l,
                status: 'Pending', selectedWorkers: const [], onAssignWorkers: () {}, onStatusChanged: (_) {}, onToggleEdit: () {}, isSaving: false,
              ),
              const SizedBox(height: 10),
              FinancialSummaryCard(totalContract: client.totalContractAmount, advanceReceived: client.advanceReceived, totalLaborCost: client.totalLaborCost, balanceDue: client.balanceDue),
              const SizedBox(height: 12),
              ActionButtonsBar(
                hasPin: false, isPinning: false, onPinLocation: () {}, onOpenCalculator: () {}, onLiveUpdate: () {}, onOpenChat: () {},
                onVoipCall: () {}, onOpenAttendance: () {}, onOpenSheetQuality: () {}, onOpenQrHistory: () {}, onOpenExpenses: () {},
                onOpenRentalDays: () {}, onOpenWages: () {}, onOpenProfit: () {}, onDelete: () {},
              ),
            ]),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('ProjectHeaderCard has 0px overflow on long SESSION unit at 300px & 360px and opens Client Photos Viewer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final client = Client(
      id: 'PCM-CLIENT_SESSION_959781593-V1',
      clientName: 'ANAGHA',
      phoneNumber: '9778083007',
      siteLocation: 'Kalpetta, Wayanad',
      unitNumber: '# PCM-CLIENT_SESSION_959781593-V1',
      clientSelfie: '',
      totalContractAmount: 8500,
      advanceReceived: 0,
      totalLaborCost: 0,
      createdAt: DateTime.now(),
    );
    final photo = GalleryPhotoItem(id: 'up_1', title: 'Common Bathroom', category: 'Common Bathroom', roomName: 'Common Bathroom', source: 'data:image/png;base64,${base64Encode(_samplePng)}', widthM: 2.0, lengthM: 3.0, boardName: 'Gyproc MR');
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: client, photo: photo, roomName: 'Room 2 - Common Bathroom', width: 2.0, length: 3.0, unitLabel: 'm', amount: 8500.0);

    await tester.pumpWidget(_cardHarness(client, 300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('ANAGHA'), findsOneWidget);
    expect(find.text('Phone: 9778083007'), findsOneWidget);
    expect(find.text('Photos (1)'), findsOneWidget);

    await tester.pumpWidget(_cardHarness(client, 360));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Photos (1)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Room 2 - Common Bathroom'), findsOneWidget);
    expect(find.textContaining('2.00m × L: 3.00m'), findsOneWidget);
    expect(find.textContaining('8,500.00'), findsOneWidget);
    expect(find.byType(GalleryWatermarkOverlay), findsWidgets);
  });
}
