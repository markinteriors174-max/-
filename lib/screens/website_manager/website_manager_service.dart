import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../services/firebase_boot_helper.dart';
import '../../services/offline_firestore_guard.dart';

class WebsiteManagerService {
  static Stream<List<Map<String, dynamic>>> streamCollection(String col) {
    if (Firebase.apps.isEmpty) return Stream.value(const []);
    return FirebaseFirestore.instance.collection(col).snapshots().map(
          (s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        );
  }

  static Future<void> addItem(String col, Map<String, dynamic> data) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    final id = (data['id'] ?? '${col}_${DateTime.now().millisecondsSinceEpoch}').toString();
    try {
      await FirebaseBootHelper.ensureAuthSession();
      await FirebaseFirestore.instance.collection(col).doc(id).set({
        ...data,
        'id': id,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 6));
      OfflineFirestoreGuard.recordSuccess();
    } catch (e) {
      OfflineFirestoreGuard.recordError('WebsiteManager.add', e);
    }
  }

  static Future<void> deleteItem(String col, String id) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    try {
      await FirebaseBootHelper.ensureAuthSession();
      await FirebaseFirestore.instance.collection(col).doc(id).delete().timeout(const Duration(seconds: 5));
      OfflineFirestoreGuard.recordSuccess();
    } catch (e) {
      OfflineFirestoreGuard.recordError('WebsiteManager.delete', e);
    }
  }
}
