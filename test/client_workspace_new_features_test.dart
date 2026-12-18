import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/clients/widgets/action_buttons_bar.dart';

void main() {
  testWidgets('ActionButtonsBar renders all 5 new feature buttons and triggers callbacks', (tester) async {
    bool materialsOpened = false;
    bool photosOpened = false;
    bool extraWorkOpened = false;
    bool whatsappOpened = false;
    bool handoverPdfOpened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActionButtonsBar(
              hasPin: false,
              isPinning: false,
              onPinLocation: () {},
              onOpenCalculator: () {},
              onLiveUpdate: () {},
              onOpenChat: () {},
              onVoipCall: () {},
              onOpenAttendance: () {},
              onOpenSheetQuality: () {},
              onOpenQrHistory: () {},
              onOpenExpenses: () {},
              onOpenRentalDays: () {},
              onOpenWages: () {},
              onOpenProfit: () {},
              onOpenMaterials: () => materialsOpened = true,
              materialsCount: 3,
              onOpenSitePhotos: () => photosOpened = true,
              photosCount: 5,
              onOpenExtraWork: () => extraWorkOpened = true,
              extraWorkTotal: 5000,
              onOpenWhatsApp: () => whatsappOpened = true,
              onOpenHandoverPdf: () => handoverPdfOpened = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('MATERIALS (3)'), findsOneWidget);
    expect(find.text('SITE PHOTOS (5)'), findsOneWidget);
    expect(find.text('EXTRA WORK (₹5,000)'), findsOneWidget);
    expect(find.text('WHATSAPP'), findsOneWidget);
    expect(find.text('HANDOVER PDF'), findsOneWidget);

    await tester.tap(find.text('MATERIALS (3)'));
    expect(materialsOpened, isTrue);

    await tester.tap(find.text('SITE PHOTOS (5)'));
    expect(photosOpened, isTrue);

    await tester.tap(find.text('EXTRA WORK (₹5,000)'));
    expect(extraWorkOpened, isTrue);

    await tester.tap(find.text('WHATSAPP'));
    expect(whatsappOpened, isTrue);

    await tester.tap(find.text('HANDOVER PDF'));
    expect(handoverPdfOpened, isTrue);
  });
}
