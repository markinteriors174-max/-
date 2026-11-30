import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class AdminFcmService {
  static Future<void> initAdminMessaging({
    required void Function(String title, String body) onForegroundPush,
  }) async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    await messaging.subscribeToTopic('pcm_wayanad_admin');

    final token = await messaging.getToken();
    if (token != null && token.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('admin_devices')
          .doc(token)
          .set({
        'token': token,
        'role': 'pcm_wayanad_admin',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      final title = msg.notification?.title ?? 'New Client Profile';
      final body = msg.notification?.body ?? 'പുതിയ ക്ലയന്റ് പ്രൊഫൈൽ വന്നു.';
      onForegroundPush(title, body);
    });
  }
}
