import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/providers/navigation_provider.dart';
import 'package:pcm_wayanad/screens/settings/notification_sound_settings_card.dart';
import 'package:pcm_wayanad/services/notification_sound_preference_helper.dart';
import 'package:pcm_wayanad/services/site_arrival_push_helper.dart';
import 'package:pcm_wayanad/services/site_folder_focus_helper.dart';
import 'package:pcm_wayanad/services/site_profile_arrival_notifier_service.dart';
import 'package:pcm_wayanad/widgets/site_arrival_banner_listener.dart';

final Uint8List _samplePng = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=');

void main() {
  testWidgets('Website profile arrival fires real push with preferred sound, folder details & site ID without duplicates or overflow', (tester) async {
    SharedPreferences.setMockInitialValues({});
    NotificationSoundPreferenceHelper.selectedSound.value = NotificationSoundPreferenceHelper.defaultSoundKey;
    expect(NotificationSoundPreferenceHelper.resolveSoundKey('bad_key'), equals('pcm_site_alert'));
    expect(NotificationSoundPreferenceHelper.channelIdFor('pcm_site_alert'), equals('pcm_new_site_channel_v2'));
    expect(NotificationSoundPreferenceHelper.channelIdFor('pcm_chime'), equals('pcm_site_arrival_pcm_chime_v1'));

    final pushed = <Map<String, String>>[];
    final played = <String>[];
    NotificationSoundPreferenceHelper.onTestPlaySound = (k) async => played.add(k);
    SiteArrivalPushHelper.onTestDispatch = (t, b, p, s, ph) async => pushed.add({'title': t, 'body': b, 'payload': p, 'sound': s, 'photo': ph});
    addTearDown(() {
      NotificationSoundPreferenceHelper.onTestPlaySound = null;
      SiteArrivalPushHelper.onTestDispatch = null;
      SiteFolderFocusHelper.clear();
      SiteProfileArrivalNotifierService.instance.resetForTesting();
    });

    final notifier = SiteProfileArrivalNotifierService.instance..resetForTesting(baselineReady: false);
    final nav = NavigationProvider();
    for (final sz in const [Size(300, 680), Size(900, 700)]) {
      tester.view.physicalSize = sz;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(ChangeNotifierProvider.value(value: nav, child: const MaterialApp(home: Scaffold(body: SiteArrivalBannerListener(child: NotificationSoundSettingsCard())))));
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);

    final oldClient = Client(id: 'old1', clientName: 'Old Client', phoneNumber: '9000000001', siteLocation: 'Sulthan Bathery', unitNumber: '# PCM-20260101-1000', clientSelfie: '', totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime(2026, 1, 1));
    final incompleteDraft = Client(id: 'google_99', clientName: 'PCM SITE', phoneNumber: '', siteLocation: '', unitNumber: '# PCM-google_99', clientSelfie: '', totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    await notifier.evaluateClients([oldClient, incompleteDraft]);
    expect(pushed, isEmpty);

    await NotificationSoundPreferenceHelper.setPreferredSound('pcm_chime');
    final photoUri = 'data:image/png;base64,${base64Encode(_samplePng)}';
    final webClient = Client(id: 'web1', clientName: 'Riya Thomas', phoneNumber: '9847012345', siteLocation: 'Kalpetta', unitNumber: '# PCM-CLIENT_SESSION_777', clientSelfie: photoUri, projectType: 'House', totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    final completedDraft = incompleteDraft.copyWith(clientName: 'Riya Complete', phoneNumber: '9847019999', siteLocation: 'Mananthavady');
    await notifier.evaluateClients([oldClient, webClient, completedDraft], forceWebSource: true);
    await notifier.evaluateClients([oldClient, webClient.copyWith(id: 'reg_CLIENT_SESSION_777', unitNumber: 'PCM-CLIENT_SESSION_777')], forceWebSource: true);
    await notifier.evaluateQueueAlert(uniqueKey: 'PCM-CLIENT_SESSION_777', title: 'New Profile', body: 'dup', unitNumber: '# PCM-CLIENT_SESSION_777');

    expect(pushed.length, equals(2));
    expect(pushed.first['title'], contains('Riya Thomas'));
    expect(pushed.first['body'], contains('9847012345'));
    expect(pushed.first['body'], contains('Kalpetta'));
    expect(pushed.first['body'], contains('House Site Folder'));
    expect(pushed.first['payload'], equals('# PCM-CLIENT_SESSION_777'));
    expect(pushed.first['sound'], equals('pcm_chime'));
    expect(pushed.first['photo'], equals(photoUri));
    expect(played, equals(['pcm_chime', 'pcm_chime']));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    expect(find.text('OPEN'), findsOneWidget);

    await tester.tap(find.text('OPEN'));
    await tester.pump();
    expect(SiteFolderFocusHelper.pendingUnit.value, equals('# PCM-CLIENT_SESSION_777'));
    expect(nav.selectedIndex, equals(1));
  });
}
