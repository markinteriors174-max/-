import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../services/firebase_boot_helper.dart';
import '../../services/offline_firestore_guard.dart';
import '../../services/pcm_photo_branding_service.dart';
import '../../services/safe_preferences.dart';

class CompanyBrandingCloudHelper {
  static Future<String> loadPhone(String fallback) async {
    final prefs = await SafePreferences.getInstance();
    final saved = (prefs?.getString('company_phone') ?? '').trim();
    return saved.isNotEmpty ? saved : fallback;
  }

  static Future<String> loadEmail([String fallback = PcmPhotoBrandingData.defaultEmail]) async {
    final prefs = await SafePreferences.getInstance();
    final saved = (prefs?.getString('company_email') ?? '').trim();
    return saved.isNotEmpty ? saved : fallback;
  }

  static Future<void> saveBranding({
    required String companyName,
    required String phoneNumber,
    String email = PcmPhotoBrandingData.defaultEmail,
    required bool youtubeEnabled,
    required String youtubeUrl,
    required bool facebookEnabled,
    required String facebookUrl,
    required bool instagramEnabled,
    required String instagramUrl,
  }) async {
    final phone = phoneNumber.trim().isNotEmpty ? phoneNumber.trim() : PcmPhotoBrandingData.defaultPhone;
    final cleanEmail = email.trim().isNotEmpty ? email.trim() : PcmPhotoBrandingData.defaultEmail;
    final prefs = await SafePreferences.getInstance();
    await prefs?.setString('company_phone', phone);
    await prefs?.setString('company_email', cleanEmail);
    final data = PcmPhotoBrandingData(
      companyName: companyName.trim().isNotEmpty ? companyName.trim() : 'PCM WAYANAD',
      phoneNumber: phone,
      email: cleanEmail,
      youtubeEnabled: youtubeEnabled,
      youtubeUrl: PcmPhotoBrandingData.normalizeYoutube(youtubeUrl),
      facebookEnabled: facebookEnabled,
      facebookUrl: PcmPhotoBrandingData.normalizeFacebook(facebookUrl),
      instagramEnabled: instagramEnabled,
      instagramUrl: PcmPhotoBrandingData.normalizeInstagram(instagramUrl),
    );
    PcmPhotoBrandingService.updateInMemory(data);
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      try {
        await FirebaseBootHelper.ensureAuthSession();
        await FirebaseFirestore.instance.collection('settings').doc('company_branding').set({
          'companyName': data.companyName,
          'phone': data.phoneNumber,
          'email': data.email,
          'youtubeEnabled': data.youtubeEnabled,
          'youtubeUrl': data.youtubeUrl,
          'facebookEnabled': data.facebookEnabled,
          'facebookUrl': data.facebookUrl,
          'instagramEnabled': data.instagramEnabled,
          'instagramUrl': data.instagramUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('CompanyBrandingCloudHelper.save', e);
      }
    }
  }
}
