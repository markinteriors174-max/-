import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'auth_service.dart';
import 'offline_firestore_guard.dart';
import 'pcm_photo_branding_data.dart';
import 'safe_preferences.dart';
export 'pcm_photo_branding_data.dart';

class PcmPhotoBrandingService {
  static final ValueNotifier<PcmPhotoBrandingData> notifier = ValueNotifier(const PcmPhotoBrandingData());
  static bool _loaded = false;
  static Future<PcmPhotoBrandingData>? _inflight;

  static Future<PcmPhotoBrandingData> ensureLoaded({bool forceRefresh = false}) {
    if (_loaded && !forceRefresh) return Future.value(notifier.value);
    return _inflight ??= _loadInternal().whenComplete(() => _inflight = null);
  }

  static String _pickNonEmpty(String? primary, String fallback) {
    final p = (primary ?? '').trim();
    return p.isNotEmpty ? p : fallback;
  }

  static Future<void> _cacheToPrefs(dynamic prefs, PcmPhotoBrandingData d) async {
    if (prefs == null) return;
    await prefs.setString('company_name', d.companyName);
    await prefs.setString('company_phone', d.phoneNumber);
    await prefs.setString('company_email', d.email);
    await prefs.setBool('social_youtube_enabled', d.youtubeEnabled);
    await prefs.setString('social_youtube_url', d.youtubeUrl);
    await prefs.setBool('social_facebook_enabled', d.facebookEnabled);
    await prefs.setString('social_facebook_url', d.facebookUrl);
    await prefs.setBool('social_instagram_enabled', d.instagramEnabled);
    await prefs.setString('social_instagram_url', d.instagramUrl);
  }

  static Future<PcmPhotoBrandingData> _loadInternal() async {
    final prefs = await SafePreferences.getInstance();
    final authPhone = AuthService.instance.userData?.phone.trim() ?? '';
    var data = PcmPhotoBrandingData(
      companyName: _pickNonEmpty(prefs?.getString('company_name'), 'PCM WAYANAD'),
      phoneNumber: _pickNonEmpty(prefs?.getString('company_phone'), _pickNonEmpty(authPhone, PcmPhotoBrandingData.defaultPhone)),
      email: _pickNonEmpty(prefs?.getString('company_email'), PcmPhotoBrandingData.defaultEmail),
      youtubeEnabled: prefs?.getBool('social_youtube_enabled') ?? true,
      youtubeUrl: PcmPhotoBrandingData.normalizeYoutube(prefs?.getString('social_youtube_url')),
      facebookEnabled: prefs?.getBool('social_facebook_enabled') ?? true,
      facebookUrl: PcmPhotoBrandingData.normalizeFacebook(prefs?.getString('social_facebook_url')),
      instagramEnabled: prefs?.getBool('social_instagram_enabled') ?? true,
      instagramUrl: PcmPhotoBrandingData.normalizeInstagram(prefs?.getString('social_instagram_url')),
    );
    notifier.value = data;
    await _cacheToPrefs(prefs, data);

    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      try {
        final doc = await FirebaseFirestore.instance.collection('settings').doc('company_branding').get().timeout(const Duration(seconds: 4));
        if (doc.exists && doc.data() != null) {
          final m = doc.data()!;
          data = PcmPhotoBrandingData(
            companyName: _pickNonEmpty(m['companyName']?.toString(), data.companyName),
            phoneNumber: _pickNonEmpty(m['phone']?.toString(), data.phoneNumber),
            email: _pickNonEmpty(m['email']?.toString(), data.email),
            youtubeEnabled: m['youtubeEnabled'] as bool? ?? data.youtubeEnabled,
            youtubeUrl: PcmPhotoBrandingData.normalizeYoutube(m['youtubeUrl']?.toString()),
            facebookEnabled: m['facebookEnabled'] as bool? ?? data.facebookEnabled,
            facebookUrl: PcmPhotoBrandingData.normalizeFacebook(m['facebookUrl']?.toString()),
            instagramEnabled: m['instagramEnabled'] as bool? ?? data.instagramEnabled,
            instagramUrl: PcmPhotoBrandingData.normalizeInstagram(m['instagramUrl']?.toString()),
          );
          notifier.value = data;
          await _cacheToPrefs(prefs, data);
        }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('PcmPhotoBrandingService.load', e);
      }
    }
    _loaded = true;
    return data;
  }

  static void updateInMemory(PcmPhotoBrandingData data) {
    _loaded = true;
    notifier.value = data;
  }
}
