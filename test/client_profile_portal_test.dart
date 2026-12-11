import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/user_model.dart';
import 'package:pcm_wayanad/screens/clients/client_profile_portal_screen.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_profile_portal_service.dart';
import 'package:pcm_wayanad/services/notification_sound_preference_helper.dart';
import 'package:pcm_wayanad/services/site_arrival_push_helper.dart';
import 'package:pcm_wayanad/services/site_folder_merge_helper.dart';
import 'package:pcm_wayanad/services/site_profile_arrival_notifier_service.dart';
import 'package:pcm_wayanad/services/uncalculated_dummy_sanitizer.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Client Profile #/client saves at ₹0, sanitizes stale 125000, shows header photo & enforces Balance Due <= 0 delete', (tester) async {
    SharedPreferences.setMockInitialValues({});
    NotificationSoundPreferenceHelper.onTestPlaySound = (_) async {};
    SiteArrivalPushHelper.onTestDispatch = (_, __, ___, ____, _____) async {};
    addTearDown(() async {
      NotificationSoundPreferenceHelper.onTestPlaySound = null;
      SiteArrivalPushHelper.onTestDispatch = null;
      SiteProfileArrivalNotifierService.instance.resetForTesting();
      await ClientProfilePortalService.clearSubmitted();
    });

    final madhuSanitized = UncalculatedDummySanitizer.sanitizeClientMap({'client_name': 'Madhu', 'phone_number': '9383406185', 'total_contract_amount': 125000.0, 'balance_due': 125000.0}, 'doc_madhu');
    expect(madhuSanitized.totalContractAmount, equals(0.0));
    expect(madhuSanitized.balanceDue, equals(0.0));
    final realCalc = UncalculatedDummySanitizer.sanitizeClientMap({'client_name': 'Calculated', 'total_contract_amount': 125000.0, 'rooms': [{'roomName': 'Hall'}]}, 'doc_real');
    expect(realCalc.totalContractAmount, equals(125000.0));

    for (final sz in const [Size(300, 760), Size(360, 760), Size(900, 800)]) {
      tester.view.physicalSize = sz;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(const MaterialApp(home: ClientProfilePortalScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);

    await tester.enterText(find.widgetWithText(TextField, 'Full Name (പേര്)'), 'Anitha Nair');
    await tester.enterText(find.widgetWithText(TextField, 'Phone Number (ഫോൺ നമ്പർ)'), '9847055443');
    await tester.enterText(find.widgetWithText(TextField, 'Location / Address (സ്ഥലം)'), 'Kalpetta, Wayanad');
    await tester.tap(find.text('Save Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    expect(find.text('Save Profile'), findsNothing);
    expect(find.text('Submitted Profile / Quotation Status'), findsOneWidget);
    expect(find.textContaining('125000'), findsNothing);
    expect(find.text('QUOTATION PENDING'), findsAtLeastNWidgets(1));
    expect(find.text('₹ 0'), findsNWidgets(3));

    await tester.ensureVisible(find.text('Delete Account'));
    await tester.tap(find.text('Delete Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('DELETE ACCOUNT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Save Profile'), findsOneWidget);

    final unpaid = SubmittedClientProfile(id: 'c_unpaid', uid: 'u1', unitNumber: '# PCM-101', name: 'Rajan', phone: '9847000011', location: 'Kalpetta', totalAmount: 50000, advancePaid: 20000, photoSource: 'data:image/png;base64,${base64Encode(_samplePng)}');
    ClientProfilePortalService.activePhotoNotifier.value = unpaid.photoSource;
    await tester.pumpWidget(MaterialApp(home: ClientProfilePortalScreen(initialSubmitted: unpaid)));
    await tester.pump();
    expect(find.text('Delete Account Locked (Balance Due: ₹30000)'), findsOneWidget);
    await tester.ensureVisible(find.textContaining('Delete Account Locked'));
    await tester.tap(find.textContaining('Delete Account Locked'));
    await tester.pump();
    expect(find.text('Deletion Locked'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pump();
    expect(ClientProfilePortalService.activePhotoNotifier.value, isNull);
    expect(find.text('Save Profile'), findsOneWidget);

    final photoUri = 'data:image/png;base64,${base64Encode(_samplePng)}';
    await SiteFolderMergeHelper.saveCachedClients([Client(id: 'PCM-MADHU', clientName: 'MADHU', phoneNumber: '9847112233', siteLocation: 'PADI', unitNumber: '# PCM-MADHU', clientSelfie: photoUri, totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now())]);
    final loaded = await ClientProfilePortalService.loadActiveProfile(authUser: AppUser(uid: 'u_madhu', name: 'MADHU', email: '', phone: '9847112233', role: UserRole.client));
    expect(loaded?.name, equals('MADHU'));
    expect(loaded?.location, equals('PADI'));
    expect(ClientProfilePortalService.activePhotoNotifier.value, equals(photoUri));
    await tester.pumpWidget(MaterialApp(home: ClientProfilePortalScreen(initialSubmitted: loaded)));
    await tester.pump();
    expect(find.text('MADHU'), findsOneWidget);
    expect(find.text('Delete Account'), findsOneWidget);
  });
}
