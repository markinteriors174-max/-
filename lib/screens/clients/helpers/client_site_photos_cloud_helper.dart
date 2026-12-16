import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../services/firebase_boot_helper.dart';
import '../../../services/offline_firestore_guard.dart';
import 'client_site_photo_entry.dart';

class ClientSitePhotosCloudHelper {
  static String cleanDocId(String raw) => raw.replaceAll('#', '').replaceAll('/', '_').trim();

  static String roomDocKey(Client client, String photoId, String roomName, {String entryId = ''}) {
    final unitPart = cleanDocId(client.unitNumber).isNotEmpty ? cleanDocId(client.unitNumber) : cleanDocId(client.id);
    if (entryId.trim().isNotEmpty) return '${unitPart}_${entryId.trim()}'.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return '${unitPart}_${photoId}_${roomName.hashCode.abs()}'.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  static List<String> _clientDocIds(Client client) => <String>{
        if (cleanDocId(client.unitNumber).isNotEmpty) cleanDocId(client.unitNumber),
        if (cleanDocId(client.id).isNotEmpty) cleanDocId(client.id),
      }.toList();

  static Future<bool> pushRoomPhoto(Client client, Map<String, dynamic> record, List<Map<String, dynamic>> refs) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return false;
    final db = FirebaseFirestore.instance;
    final key = roomDocKey(client, (record['photoId'] ?? '').toString(), (record['roomName'] ?? '').toString(), entryId: (record['entryId'] ?? '').toString());
    final payload = {...record, 'updatedAt': FieldValue.serverTimestamp()};
    try {
      await FirebaseBootHelper.ensureAuthSession();
      await db.collection('site_room_photos').doc(key).set(payload, SetOptions(merge: true)).timeout(const Duration(seconds: 8));
      for (final cid in _clientDocIds(client)) {
        await db.collection('clients').doc(cid).collection('room_photos').doc(key).set(payload, SetOptions(merge: true)).timeout(const Duration(seconds: 8));
        await db.collection('clients').doc(cid).set({'roomPhotoCount': refs.length, 'roomPhotoRefs': refs}, SetOptions(merge: true)).timeout(const Duration(seconds: 6));
        await db.collection('quotations').doc(cid).set({'roomPhotoCount': refs.length, 'roomPhotoRefs': refs}, SetOptions(merge: true)).timeout(const Duration(seconds: 6));
      }
      OfflineFirestoreGuard.recordSuccess();
      return true;
    } catch (e) {
      OfflineFirestoreGuard.recordError('ClientSitePhotosCloud.push', e);
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchCloudRoomPhotos(Client client) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return const [];
    final db = FirebaseFirestore.instance;
    final norm = ClientService.normalizeUnitNumber(client.unitNumber);
    final rows = <Map<String, dynamic>>[];
    for (final cid in _clientDocIds(client)) {
      try {
        final sub = await db.collection('clients').doc(cid).collection('room_photos').get().timeout(const Duration(seconds: 6));
        for (final d in sub.docs) { rows.add({...d.data(), '_docId': d.id}); }
      } catch (_) {}
      for (final col in const ['clients', 'quotations']) {
        try {
          final doc = await db.collection(col).doc(cid).get().timeout(const Duration(seconds: 4));
          final list = doc.data()?['roomPhotos'];
          if (list is List) rows.addAll(list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
        } catch (_) {}
      }
    }
    for (final fieldVal in <Map<String, String>>[
      {'field': 'unitNumber', 'val': norm},
      if (cleanDocId(client.unitNumber).isNotEmpty) {'field': 'unitNumber', 'val': cleanDocId(client.unitNumber)},
      if (client.id.trim().isNotEmpty) {'field': 'clientId', 'val': client.id.trim()},
    ]) {
      try {
        final qs = await db.collection('site_room_photos').where(fieldVal['field']!, isEqualTo: fieldVal['val']).get().timeout(const Duration(seconds: 6));
        for (final d in qs.docs) { rows.add({...d.data(), '_docId': d.id}); }
      } catch (_) {}
    }
    return rows;
  }

  static Future<void> deleteRoomPhoto(Client client, ClientSitePhotoEntry entry, List<Map<String, dynamic>> remainingRefs) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    await FirebaseBootHelper.ensureAuthSession();
    final db = FirebaseFirestore.instance;
    final legacyKey = '${cleanDocId(client.unitNumber)}_${entry.photoId}'.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final keys = <String>{roomDocKey(client, entry.photoId, entry.roomName, entryId: entry.entryId), legacyKey};
    for (final k in keys) {
      try { await db.collection('site_room_photos').doc(k).delete(); } catch (_) {}
    }
    for (final cid in _clientDocIds(client)) {
      for (final k in keys) {
        try { await db.collection('clients').doc(cid).collection('room_photos').doc(k).delete(); } catch (_) {}
      }
      try {
        await db.collection('clients').doc(cid).set({'roomPhotoCount': remainingRefs.length, 'roomPhotoRefs': remainingRefs}, SetOptions(merge: true));
        await db.collection('quotations').doc(cid).set({'roomPhotoCount': remainingRefs.length, 'roomPhotoRefs': remainingRefs}, SetOptions(merge: true));
      } catch (_) {}
    }
  }
}
