import 'package:cloud_firestore/cloud_firestore.dart';

class ClientPushSender {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> sendNewProfileAlert({
    required String clientName,
    String? phone,
  }) async {
    final cleanName = clientName.trim();
    final cleanPhone = (phone ?? '').trim();
    final bodyText = cleanPhone.isNotEmpty
        ? '$cleanName ($cleanPhone) പുതിയ ക്ലയന്റ് പ്രൊഫൈൽ ക്രിയേറ്റ് ചെയ്തു.'
        : '$cleanName പുതിയ ക്ലയന്റ് പ്രൊഫൈൽ ക്രിയേറ്റ് ചെയ്തു.';

    await _db.collection('admin_push_queue').add({
      'title': 'New Client Profile',
      'body': bodyText,
      'clientName': cleanName,
      'target': 'pcm_wayanad_admin',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
