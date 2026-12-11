import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_sound_preference_helper.dart';
import 'offline_firestore_guard.dart';
import 'site_arrival_image_decoder.dart';
import 'site_profile_arrival_notifier_service.dart';

class SiteArrivalPushHelper {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false, _fcmAttached = false;
  static void Function(String unitNumber)? _onTap;
  @visibleForTesting
  static Future<void> Function(String title, String body, String payload, String soundKey, String photoSource)? onTestDispatch;

  static Future<void> init({void Function(String unitNumber)? onTapPayload}) async {
    _onTap = onTapPayload ?? _onTap;
    if (_initialized || kIsWeb) { _initialized = true; return; }
    try {
      const initSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(requestAlertPermission: true, requestBadgePermission: true, requestSoundPermission: true),
      );
      await _plugin.initialize(settings: initSettings, onDidReceiveNotificationResponse: (r) { if ((r.payload ?? '').trim().isNotEmpty) _onTap?.call(r.payload!.trim()); });
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      for (final opt in NotificationSoundPreferenceHelper.options) { await ensureChannel(opt.key); }
      await _initFcmListeners();
    } catch (e) { if (kDebugMode) debugPrint('SiteArrivalPushHelper init notice: $e'); }
    _initialized = true;
  }

  static Future<void> _initFcmListeners() async {
    if (_fcmAttached || Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    _fcmAttached = true;
    final msg = FirebaseMessaging.instance;
    final perm = await msg.requestPermission(alert: true, badge: true, sound: true);
    if (perm.authorizationStatus != AuthorizationStatus.authorized && perm.authorizationStatus != AuthorizationStatus.provisional) return;
    msg.subscribeToTopic('pcm_admin_updates').catchError((_) {});
    msg.subscribeToTopic('pcm_site_folders').catchError((_) {});
    void saveToken(String? tok) {
      if (tok == null || tok.isEmpty) return;
      FirebaseFirestore.instance.collection('admin_fcm_tokens').doc(tok).set({'token': tok, 'platform': defaultTargetPlatform.name, 'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true)).catchError((_) {});
    }
    try { saveToken(await msg.getToken()); msg.onTokenRefresh.listen(saveToken); } catch (_) {}
    FirebaseMessaging.onMessage.listen((m) {
      final d = m.data;
      final unit = (d['unitNumber'] ?? m.messageId ?? '').toString();
      if (unit.isNotEmpty && !SiteProfileArrivalNotifierService.instance.claimPushKey(unit)) return;
      showArrivalPush(title: m.notification?.title ?? d['title']?.toString() ?? 'New Site Profile', body: m.notification?.body ?? d['body']?.toString() ?? 'Website client arrived in Site Folder', unitNumber: unit, photoSource: (d['photoUrl'] ?? d['photo'] ?? '').toString());
    });
    FirebaseMessaging.onMessageOpenedApp.listen((m) { final u = (m.data['unitNumber'] ?? '').toString().trim(); if (u.isNotEmpty) _onTap?.call(u); });
    final initial = await msg.getInitialMessage();
    final initUnit = (initial?.data['unitNumber'] ?? '').toString().trim();
    if (initUnit.isNotEmpty) Future.delayed(const Duration(milliseconds: 600), () => _onTap?.call(initUnit));
  }

  static Future<void> ensureChannel(String soundKey) async {
    if (kIsWeb) return;
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return;
    final safe = NotificationSoundPreferenceHelper.resolveSoundKey(soundKey);
    await androidImpl.createNotificationChannel(AndroidNotificationChannel(
      NotificationSoundPreferenceHelper.channelIdFor(safe), 'PCM New Website Site Alerts ($safe)',
      description: 'Dedicated high-priority alerts for new website site profiles',
      importance: Importance.max, playSound: true, enableVibration: true,
      sound: safe == 'system_default' ? null : RawResourceAndroidNotificationSound(safe),
    ));
  }

  static Future<void> showArrivalPush({required String title, required String body, required String unitNumber, String photoSource = ''}) async {
    final soundKey = await NotificationSoundPreferenceHelper.ensureLoaded();
    if (kIsWeb || onTestDispatch != null || NotificationSoundPreferenceHelper.hasTestPlayer) {
      await NotificationSoundPreferenceHelper.playPreferredSound(overrideKey: soundKey);
    }
    if (onTestDispatch != null) { await onTestDispatch!(title, body, unitNumber, soundKey, photoSource); return; }
    if (kIsWeb) return;
    try {
      await init();
      await ensureChannel(soundKey);
      final photoBytes = await SiteArrivalImageDecoder.decodeToBytes(photoSource);
      final bitmap = photoBytes != null ? ByteArrayAndroidBitmap(photoBytes) : null;
      final style = bitmap != null ? BigPictureStyleInformation(bitmap, largeIcon: bitmap, contentTitle: title, summaryText: body) : BigTextStyleInformation(body, contentTitle: title);
      final android = AndroidNotificationDetails(
        NotificationSoundPreferenceHelper.channelIdFor(soundKey), 'PCM New Website Site Alerts',
        channelDescription: 'Push alerts with preferred sound and details for website arrivals',
        importance: Importance.max, priority: Priority.high, playSound: true, enableVibration: true,
        largeIcon: bitmap, styleInformation: style,
        sound: soundKey == 'system_default' ? null : RawResourceAndroidNotificationSound(soundKey), icon: '@mipmap/ic_launcher',
      );
      await _plugin.show(id: DateTime.now().millisecondsSinceEpoch.remainder(100000), title: title, body: body, notificationDetails: NotificationDetails(android: android, iOS: const DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true)), payload: unitNumber);
    } catch (e) {
      await NotificationSoundPreferenceHelper.playPreferredSound(overrideKey: soundKey);
      if (kDebugMode) debugPrint('SiteArrivalPushHelper show notice: $e');
    }
  }
}
