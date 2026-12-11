import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'offline_firestore_guard.dart';
import 'safe_preferences.dart';
import 'web_chime_audio.dart';

class NotificationSoundOption {
  final String key;
  final String label;
  const NotificationSoundOption(this.key, this.label);
}

class NotificationSoundPreferenceHelper {
  static const String prefKey = 'preferred_notification_sound';
  static const String defaultChannelId = 'pcm_new_site_channel_v2';
  static const String defaultSoundKey = 'pcm_site_alert';
  static const List<NotificationSoundOption> options = [
    NotificationSoundOption('pcm_site_alert', 'PCM Site Alert (Double-Chime Bell)'),
    NotificationSoundOption('pcm_chime', 'PCM Crystal Chime'),
    NotificationSoundOption('pcm_alert_bell', 'PCM Executive Bell'),
    NotificationSoundOption('pcm_soft_ping', 'PCM Soft Ping'),
    NotificationSoundOption('system_default', 'Device Default Sound'),
  ];

  static final ValueNotifier<String> selectedSound = ValueNotifier<String>(defaultSoundKey);
  static bool _loaded = false;
  @visibleForTesting
  static Future<void> Function(String soundKey)? onTestPlaySound;
  static bool get hasTestPlayer => onTestPlaySound != null;

  static String resolveSoundKey(String? soundKey) => options.any((o) => o.key == soundKey) ? soundKey! : defaultSoundKey;

  static String channelIdFor(String soundKey) {
    final safe = resolveSoundKey(soundKey);
    return safe == defaultSoundKey ? defaultChannelId : 'pcm_site_arrival_${safe}_v1';
  }

  static Future<String> ensureLoaded({bool force = false}) async {
    if (_loaded && !force) return selectedSound.value;
    final prefs = await SafePreferences.getInstance();
    final local = (prefs?.getString(prefKey) ?? '').trim();
    if (local.isNotEmpty && options.any((o) => o.key == local)) selectedSound.value = local;
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      try {
        final doc = await FirebaseFirestore.instance.collection('settings').doc('company_branding').get().timeout(const Duration(seconds: 4));
        final cloudSound = (doc.data()?['preferredSound'] ?? '').toString().trim();
        if (cloudSound.isNotEmpty && options.any((o) => o.key == cloudSound)) {
          selectedSound.value = cloudSound;
          await prefs?.setString(prefKey, cloudSound);
        }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('SoundPref.load', e);
      }
    }
    _loaded = true;
    return selectedSound.value;
  }

  static Future<void> setPreferredSound(String soundKey) async {
    final safe = resolveSoundKey(soundKey);
    selectedSound.value = safe;
    _loaded = true;
    final prefs = await SafePreferences.getInstance();
    await prefs?.setString(prefKey, safe);
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      try {
        await FirebaseFirestore.instance.collection('settings').doc('company_branding').set({'preferredSound': safe, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('SoundPref.save', e);
      }
    }
  }

  static Future<void> playPreferredSound({String? overrideKey}) async {
    final key = resolveSoundKey(overrideKey ?? selectedSound.value);
    if (onTestPlaySound != null) { await onTestPlaySound!(key); return; }
    final assetName = key == 'system_default' ? 'sounds/$defaultSoundKey.wav' : 'sounds/$key.wav';
    if (kIsWeb) {
      final played = await WebChimeAudio.playDoubleChime();
      if (played) return;
    }
    try {
      final player = AudioPlayer();
      await player.play(AssetSource(assetName));
      Future.delayed(const Duration(seconds: 3), () => player.dispose().catchError((_) {}));
    } catch (_) {
      try {
        final fallback = AudioPlayer();
        await fallback.play(AssetSource('sounds/$defaultSoundKey.wav'));
        Future.delayed(const Duration(seconds: 3), () => fallback.dispose().catchError((_) {}));
      } catch (_) {
        await WebChimeAudio.playDoubleChime();
      }
    }
  }
}
