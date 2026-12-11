import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../models/client_model.dart';
import '../../../models/user_model.dart';
import '../../../services/client_deduplication_helper.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/site_folder_merge_helper.dart';
import '../../../services/uncalculated_dummy_sanitizer.dart';

class ClientProfileLookupHelper {
  static String digits10(String phone) => ClientDeduplicationHelper.digits10(phone);

  static bool _matchesUser(Map<String, dynamic> m, String id, String uid, String email, String ph10, String nameL, Set<String> sites) {
    if (m['isDeleted'] == true || m['is_deleted'] == true) return false;
    final mid = id.replaceAll('#', '').trim().toLowerCase();
    final mUid = (m['uid'] ?? m['clientUid'] ?? m['clientId'] ?? '').toString().replaceAll('#', '').trim().toLowerCase();
    if (uid.isNotEmpty && (mid == uid.toLowerCase() || mUid == uid.toLowerCase())) return true;
    if (sites.contains(mid) || sites.contains(mUid)) return true;
    final mEmail = (m['email'] ?? m['clientEmail'] ?? '').toString().trim().toLowerCase();
    if (email.isNotEmpty && mEmail == email) return true;
    final mPh = digits10((m['phone'] ?? m['phoneNumber'] ?? m['phone_number'] ?? m['clientPhone'] ?? '').toString());
    if (ph10.length >= 8 && mPh == ph10) return true;
    final mName = (m['name'] ?? m['clientName'] ?? m['client_name'] ?? '').toString().trim().toLowerCase();
    return nameL.isNotEmpty && nameL != 'guest' && nameL != 'admin' && mName.isNotEmpty && mName == nameL;
  }

  static Future<Client?> findForAuthUser(AppUser? user) async {
    if (user == null || user.uid.trim().isEmpty || user.uid == 'master-admin-bypass') return null;
    final uid = user.uid.trim(), email = user.email.trim().toLowerCase(), ph10 = digits10(user.phone), nameL = user.name.trim().toLowerCase();
    final sites = user.assignedSites.map((e) => e.replaceAll('#', '').trim().toLowerCase()).where((e) => e.isNotEmpty).toSet();
    final hits = <Client>[];
    for (final c in await SiteFolderMergeHelper.loadCachedClients()) {
      if (_matchesUser(c.toMap(), c.id, uid, email, ph10, nameL, sites)) hits.add(UncalculatedDummySanitizer.sanitizeClientMap(c.toMap(), c.id));
    }
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      try {
        for (final col in const ['clients', 'quotations', 'projects', 'client_profiles', 'clientPortalSites']) {
          final snap = await FirebaseFirestore.instance.collection(col).limit(80).get().timeout(const Duration(seconds: 4));
          for (final d in snap.docs) { if (_matchesUser(d.data(), d.id, uid, email, ph10, nameL, sites)) hits.add(UncalculatedDummySanitizer.sanitizeClientMap(d.data(), d.id, sourceCol: col)); }
        }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) { OfflineFirestoreGuard.recordError('ClientProfileLookup.auth', e); }
    }
    if (hits.isEmpty) return null;
    return ClientDeduplicationHelper.consolidate(hits).first;
  }

  static Future<Client?> findExistingByPhone(String phone, {String? preferredId, String? expectedName}) async {
    final tail10 = digits10(phone), pref = (preferredId ?? '').trim().toLowerCase();
    final normExp = (expectedName ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    bool nameOk(Client c) => normExp.isEmpty || ClientDeduplicationHelper.isDraftName(c.clientName) || c.clientName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') == normExp;
    final hits = <Client>[];
    for (final c in await SiteFolderMergeHelper.loadCachedClients()) {
      if ((pref.isNotEmpty && (c.id.toLowerCase() == pref || c.unitNumber.toLowerCase() == pref || (c.email ?? '').toLowerCase() == pref)) || (tail10.length >= 8 && digits10(c.phoneNumber) == tail10 && nameOk(c))) hits.add(c);
    }
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud() && (tail10.length >= 8 || pref.isNotEmpty)) {
      try {
        for (final col in const ['clients', 'quotations', 'projects', 'client_profiles']) {
          final snap = await FirebaseFirestore.instance.collection(col).limit(100).get().timeout(const Duration(seconds: 4));
          for (final d in snap.docs) {
            final m = d.data();
            if (m['isDeleted'] == true || m['is_deleted'] == true) continue;
            final c = UncalculatedDummySanitizer.sanitizeClientMap(m, d.id, sourceCol: col);
            if ((tail10.length >= 8 && digits10(c.phoneNumber) == tail10 && nameOk(c)) || (pref.isNotEmpty && (c.id.toLowerCase() == pref || (c.email ?? '').toLowerCase() == pref))) hits.add(c);
          }
        }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) { OfflineFirestoreGuard.recordError('ClientProfileLookup', e); }
    }
    if (hits.isEmpty) return null;
    return ClientDeduplicationHelper.consolidate(hits).first;
  }
}
