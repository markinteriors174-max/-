import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../../models/client_model.dart';
import '../../../models/user_model.dart';
import '../../../services/client_push_sender.dart';
import '../../../services/client_service.dart';
import '../../../services/firebase_boot_helper.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/safe_preferences.dart';
import '../../../services/site_folder_merge_helper.dart';
import '../../../services/site_folder_stream_service.dart';
import '../../../services/site_profile_arrival_notifier_service.dart';
import '../../home/gallery/gallery_image_compressor.dart';
import 'client_profile_lookup_helper.dart';
import 'submitted_client_profile.dart';
export 'submitted_client_profile.dart';

class ClientProfilePortalService {
  static const String _activeUidKey = 'pcm_active_profile_uid_v1';
  static const List<String> _cols = ['clients', 'client_profiles', 'projects', 'registrations', 'clientPortalSites'];
  static String _scopedPrefKey(String uid) => 'pcm_submitted_profile_${uid.trim().isEmpty ? 'guest' : uid.trim()}_v1';
  static final ValueNotifier<String?> activePhotoNotifier = ValueNotifier<String?>(null);
  static final ValueNotifier<String> activeInitialNotifier = ValueNotifier<String>('M');

  static void _syncHeader(SubmittedClientProfile p) {
    activePhotoNotifier.value = p.photoSource.isNotEmpty ? p.photoSource : null;
    activeInitialNotifier.value = p.name.isNotEmpty ? p.name[0].toUpperCase() : 'M';
  }

  static Future<void> _savePref(String uid, SubmittedClientProfile sub) async {
    try {
      final prefs = await SafePreferences.getInstance();
      await prefs?.setString(_activeUidKey, uid);
      await prefs?.setString(_scopedPrefKey(uid), jsonEncode(sub.toJson()));
    } catch (_) {}
  }

  static Future<SubmittedClientProfile?> loadLastSubmitted({String? scopeUid}) async {
    try {
      final prefs = await SafePreferences.getInstance();
      final uid = (scopeUid ?? '').trim().isNotEmpty ? scopeUid!.trim() : (prefs?.getString(_activeUidKey) ?? '').trim();
      final raw = uid.isNotEmpty ? prefs?.getString(_scopedPrefKey(uid)) : null;
      if (raw == null || raw.trim().isEmpty) { activePhotoNotifier.value = null; return null; }
      final sub = SubmittedClientProfile.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      if (sub.id.isEmpty && sub.name.isEmpty) return null;
      _syncHeader(sub);
      return sub;
    } catch (_) { return null; }
  }

  static Future<SubmittedClientProfile?> loadActiveProfile({AppUser? authUser}) async {
    final uid = (authUser != null && authUser.uid != 'master-admin-bypass') ? authUser.uid : null;
    final cached = await loadLastSubmitted(scopeUid: uid);
    if (cached != null) return cached;
    final matched = await ClientProfileLookupHelper.findForAuthUser(authUser);
    if (matched == null) return null;
    final sub = SubmittedClientProfile(id: matched.id, uid: authUser!.uid, unitNumber: matched.unitNumber, name: matched.clientName, phone: matched.phoneNumber, location: matched.siteLocation, photoSource: matched.clientSelfie, status: matched.status, totalAmount: matched.totalContractAmount, discount: matched.discount, advancePaid: matched.advanceReceived, updatedAtIso: DateTime.now().toIso8601String());
    await _savePref(authUser.uid, sub);
    _syncHeader(sub);
    return sub;
  }

  static Future<void> clearSubmitted({String? scopeUid}) async {
    try {
      final prefs = await SafePreferences.getInstance();
      final uid = (scopeUid ?? '').trim().isNotEmpty ? scopeUid!.trim() : (prefs?.getString(_activeUidKey) ?? '').trim();
      if (uid.isNotEmpty) await prefs?.remove(_scopedPrefKey(uid));
      await prefs?.remove(_activeUidKey);
    } catch (_) {}
    activePhotoNotifier.value = null;
  }

  static Future<SubmittedClientProfile> saveOrUpdateProfile({required String name, required String phone, String location = '', String siteLocation = '', String uid = '', Uint8List? imageBytes, String existingPhoto = '', String? existingId, String? existingUnit}) async {
    final cleanName = name.trim(), cleanPhone = phone.trim(), cleanLoc = (location.trim().isNotEmpty ? location : siteLocation).trim();
    final matched = await ClientProfileLookupHelper.findExistingByPhone(cleanPhone, preferredId: existingId ?? existingUnit, expectedName: cleanName);
    final rawId = matched?.id.isNotEmpty == true ? matched!.id : ((existingId ?? '').trim().isNotEmpty ? existingId!.trim() : 'PCM-${DateTime.now().millisecondsSinceEpoch}');
    final effectiveUid = uid.trim().isNotEmpty ? uid.trim() : rawId;
    final unit = matched?.unitNumber.isNotEmpty == true ? matched!.unitNumber : ((existingUnit ?? '').trim().isNotEmpty ? ClientService.normalizeUnitNumber(existingUnit!) : ClientService.normalizeUnitNumber(rawId));
    final docId = unit.replaceAll('#', '').trim();
    final photo = (imageBytes != null && imageBytes.isNotEmpty) ? await GalleryImageCompressor.compressToDataUri(imageBytes) : (existingPhoto.trim().isNotEmpty && !existingPhoto.startsWith('blob:') ? existingPhoto.trim() : (matched?.clientSelfie ?? ''));
    final nowIso = DateTime.now().toIso8601String();
    final client = Client(id: docId, clientName: cleanName, phoneNumber: cleanPhone, siteLocation: cleanLoc, unitNumber: unit, clientSelfie: photo, totalContractAmount: matched?.totalContractAmount ?? 0.0, advanceReceived: matched?.advanceReceived ?? 0.0, totalLaborCost: 0.0, status: matched?.status ?? 'Pending', createdAt: matched?.createdAt ?? DateTime.now(), discount: matched?.discount ?? 0.0);
    final map = <String, Client>{for (final c in await SiteFolderMergeHelper.loadCachedClients()) c.id: c};
    SiteFolderMergeHelper.mergeClient(map, client, docId, preferFinancial: false); map[docId] = client;
    await SiteFolderMergeHelper.saveCachedClients(map.values.toList());
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      await FirebaseBootHelper.ensureAuthSession();
      final cloudMap = {...client.toMap(), 'uid': effectiveUid, 'name': cleanName, 'phone': cleanPhone, 'location': cleanLoc, 'clientName': cleanName, 'phoneNumber': cleanPhone, 'siteLocation': cleanLoc, 'photoUrl': photo, 'source': 'web_portal', 'updatedAtIso': nowIso, 'updatedAt': FieldValue.serverTimestamp()};
      for (final col in _cols) { try { await FirebaseFirestore.instance.collection(col).doc(docId).set(cloudMap, SetOptions(merge: true)).timeout(const Duration(seconds: 5)); } catch (_) {} }
      await ClientPushSender.sendNewProfileAlert(clientName: cleanName, phone: cleanPhone, unitNumber: unit, siteLocation: cleanLoc);
    }
    await SiteProfileArrivalNotifierService.instance.evaluateClients([client], forceWebSource: true);
    final result = SubmittedClientProfile(id: docId, uid: effectiveUid, unitNumber: unit, name: cleanName, phone: cleanPhone, location: cleanLoc, photoSource: photo, status: client.status, totalAmount: client.totalContractAmount, discount: client.discount, advancePaid: client.advanceReceived, updatedAtIso: nowIso);
    await _savePref(effectiveUid, result);
    _syncHeader(result);
    return result;
  }

  static Future<void> deleteProfileAccount(SubmittedClientProfile profile) async {
    if (profile.balanceDue > 0) throw StateError('Clear pending balance ₹${profile.balanceDue.toStringAsFixed(0)} before deleting account.');
    await SiteFolderMergeHelper.saveCachedClients((await SiteFolderMergeHelper.loadCachedClients()).where((c) => c.id != profile.id && c.unitNumber != profile.unitNumber).toList());
    SiteFolderStreamService.instance.invalidateDeletedUnit(profile.unitNumber);
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      await FirebaseBootHelper.ensureAuthSession();
      for (final col in _cols) { try { await FirebaseFirestore.instance.collection(col).doc(profile.id).set({'isDeleted': true, 'deletedAt': DateTime.now().toIso8601String(), 'photoUrl': ''}, SetOptions(merge: true)).timeout(const Duration(seconds: 5)); } catch (_) {} }
    }
    await clearSubmitted(scopeUid: profile.uid);
  }
}
