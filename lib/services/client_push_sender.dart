import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'notification_sound_preference_helper.dart';
import 'offline_firestore_guard.dart';

class ClientPushSender {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static Future<void> sendNewProfileAlert({
    required String clientName,
    String? phone,
    String? unitNumber,
    String? siteLocation,
  }) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.shouldAttemptCloud()) return;
    final cleanName = clientName.trim().isNotEmpty ? clientName.trim() : 'Website Client';
    final cleanPhone = (phone ?? '').trim();
    final cleanLoc = (siteLocation ?? '').trim();
    final cleanUnit = (unitNumber ?? '').trim();
    final parts = [if (cleanPhone.isNotEmpty) 'Ph: $cleanPhone', if (cleanLoc.isNotEmpty) cleanLoc, if (cleanUnit.isNotEmpty) '($cleanUnit)'];
    final bodyText = parts.isNotEmpty ? '$cleanName arrived in Site Folder • ${parts.join(' • ')}' : '$cleanName പുതിയ ക്ലയന്റ് പ്രൊഫൈൽ ക്രിയേറ്റ് ചെയ്തു.';
    final soundKey = await NotificationSoundPreferenceHelper.ensureLoaded();
    final payload = {
      'title': 'New Client Profile: $cleanName',
      'body': bodyText,
      'clientName': cleanName,
      if (cleanUnit.isNotEmpty) 'unitNumber': cleanUnit,
      if (cleanLoc.isNotEmpty) 'siteLocation': cleanLoc,
      'sound': soundKey,
      'target': 'pcm_wayanad_admin',
      'isRead': false,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    try {
      await _db.collection('admin_push_queue').add(payload);
      OfflineFirestoreGuard.recordSuccess();
    } catch (e) {
      OfflineFirestoreGuard.recordError('ClientPushSender', e);
    }
  }
}
