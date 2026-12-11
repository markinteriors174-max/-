import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/safe_preferences.dart';
import '../../../services/shared_firestore_streams.dart';
import '../../../utils/calculator_utils.dart';
import 'client_site_photos_cloud_helper.dart';

class ClientProfilePhotoLookupHelper {
  static String _hiddenKey(String unit) =>
      'pcm_site_hidden_photos_${ClientService.normalizeUnitNumber(unit).replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '')}';

  static Future<Set<String>> loadHiddenKeys(String unit) async {
    try {
      final raw = (await SafePreferences.getInstance())?.getString(_hiddenKey(unit));
      return (raw == null || raw.isEmpty) ? const <String>{} : Set<String>.from(jsonDecode(raw) as List);
    } catch (_) { return const <String>{}; }
  }

  static Future<void> hidePhotoKey(String unit, List<String> keysToHide) async {
    final next = {...await loadHiddenKeys(unit), ...keysToHide.where((k) => k.trim().isNotEmpty)}.toList();
    try {
      final prefs = await SafePreferences.getInstance();
      await prefs?.setString(_hiddenKey(unit), jsonEncode(next));
    } catch (_) {}
  }

  static bool _matchesClient(Map<String, dynamic> data, String docId, String normUnit, String cleanId, String normPhone) {
    final rawUnit = (data['unitNumber'] ?? data['unit_number'] ?? data['projectId'] ?? data['siteId'] ?? '').toString().trim();
    final docUnit = rawUnit.isNotEmpty ? ClientService.normalizeUnitNumber(rawUnit) : '';
    final docClean = docUnit.isNotEmpty ? ClientSitePhotosCloudHelper.cleanDocId(docUnit) : '';
    if (normUnit.isNotEmpty && docUnit.isNotEmpty && docUnit == normUnit) return true;
    if (cleanId.isNotEmpty && ((docClean.isNotEmpty && docClean == cleanId) || docId == cleanId || docId == normUnit)) return true;
    // Only match by phone when the target record does not belong to a different siteId
    if (docClean.isNotEmpty && cleanId.isNotEmpty && docClean != cleanId) return false;
    final p = CalculatorUtils.normalizePhone((data['phone'] ?? data['phone_number'] ?? data['phoneNumber'] ?? data['mobile'] ?? '').toString());
    return normPhone.length >= 10 && p == normPhone && cleanId.isEmpty;
  }

  static String findProfilePhotoInMemory(String unitNumber, String clientPhone) {
    if (Firebase.apps.isEmpty) return '';
    final norm = ClientService.normalizeUnitNumber(unitNumber);
    final cleanId = ClientSitePhotosCloudHelper.cleanDocId(norm);
    final phone = CalculatorUtils.normalizePhone(clientPhone);
    for (final col in const ['clients', 'client_profiles', 'registrations', 'submissions', 'projects']) {
      for (final doc in SharedFirestoreStreams.latestSnapshot(col)?.docs ?? const []) {
        final data = doc.data();
        if (_matchesClient(data, doc.id, norm, cleanId, phone)) {
          final url = Client.extractPhotoUrl(data);
          if (url.isNotEmpty) return url;
        }
      }
    }
    return '';
  }

  static Future<String> resolveProfilePhoto({required String unitNumber, String clientPhone = '', String clientSelfie = ''}) async {
    if (clientSelfie.trim().isNotEmpty && !clientSelfie.startsWith('blob:')) return clientSelfie.trim();
    final mem = findProfilePhotoInMemory(unitNumber, clientPhone);
    if (mem.isNotEmpty) return mem;
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return '';
    final norm = ClientService.normalizeUnitNumber(unitNumber);
    final cleanId = ClientSitePhotosCloudHelper.cleanDocId(norm);
    final db = FirebaseFirestore.instance;
    for (final pair in <List<String>>[
      ['clients', cleanId], ['clients', norm], ['registrations', cleanId], ['registrations', 'reg_$cleanId'], ['client_profiles', cleanId],
    ]) {
      try {
        final d = await db.collection(pair[0]).doc(pair[1]).get().timeout(const Duration(seconds: 3));
        if (d.exists && d.data() != null) {
          final url = Client.extractPhotoUrl(d.data()!);
          if (url.isNotEmpty) return url;
        }
      } catch (_) {}
    }
    final phone = CalculatorUtils.normalizePhone(clientPhone);
    if (phone.length >= 10) {
      for (final col in const ['registrations', 'client_profiles']) {
        try {
          final snap = await db.collection(col).where('phone', isEqualTo: phone).limit(3).get().timeout(const Duration(seconds: 3));
          for (final d in snap.docs) {
            final url = Client.extractPhotoUrl(d.data());
            if (url.isNotEmpty) return url;
          }
        } catch (_) {}
      }
    }
    return '';
  }
}
