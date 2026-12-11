import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/client_model.dart';
import '../screens/clients/helpers/client_profile_photo_lookup_helper.dart';
import 'offline_firestore_guard.dart';
import 'safe_preferences.dart';
import 'site_arrival_cloud_watcher.dart';
import 'site_arrival_dedup_helper.dart';
import 'site_arrival_push_helper.dart';
import 'site_folder_stream_service.dart';

class SiteArrivalAlert {
  final String title, body, clientName, phoneNumber, siteLocation, unitNumber, photoSource;
  const SiteArrivalAlert({required this.title, required this.body, required this.clientName, required this.phoneNumber, required this.siteLocation, required this.unitNumber, this.photoSource = ''});
}

class SiteProfileArrivalNotifierService {
  static final SiteProfileArrivalNotifierService instance = SiteProfileArrivalNotifierService._();
  SiteProfileArrivalNotifierService._();
  static const String _seenPrefKey = 'pcm_seen_site_arrival_keys_v1';

  final StreamController<SiteArrivalAlert> _alertCtrl = StreamController<SiteArrivalAlert>.broadcast();
  Stream<SiteArrivalAlert> get arrivals => _alertCtrl.stream;
  final Set<String> _seenKeys = <String>{};
  bool _prefsLoaded = false, _baselineReady = false;
  final List<StreamSubscription> _subs = [];

  Future<void> _loadSeen() async {
    if (_prefsLoaded) return;
    _prefsLoaded = true;
    try {
      final raw = (await SafePreferences.getInstance())?.getString(_seenPrefKey);
      if (raw != null && raw.isNotEmpty) { _seenKeys.addAll(Set<String>.from(jsonDecode(raw) as List)); _baselineReady = true; }
    } catch (_) {}
  }

  Future<void> _saveSeen() async {
    try {
      final kept = _seenKeys.length > 400 ? _seenKeys.skip(_seenKeys.length - 400).toList() : _seenKeys.toList();
      await (await SafePreferences.getInstance())?.setString(_seenPrefKey, jsonEncode(kept));
    } catch (_) {}
  }

  bool claimPushKey(String rawKey) {
    final norm = SiteArrivalDedupHelper.canonicalFromRaw(rawKey);
    if (norm.isEmpty) return true;
    final added = _seenKeys.add(norm);
    if (added) _saveSeen();
    return added;
  }

  Future<void> startMonitoring() async {
    await _loadSeen();
    if (_subs.isNotEmpty) return;
    _subs.add(SiteFolderStreamService.instance.stream.listen((c) => evaluateClients(c), onError: (Object e) => OfflineFirestoreGuard.recordError('Arrival.siteFolder', e)));
    _subs.addAll(SiteArrivalCloudWatcher.attach(onClients: evaluateClients, onQueueAlert: evaluateQueueAlert));
  }

  Future<void> evaluateQueueAlert({required String uniqueKey, required String title, required String body, required String unitNumber, String photoSource = ''}) async {
    await _loadSeen();
    if (!claimPushKey(uniqueKey)) return;
    if (!_alertCtrl.isClosed) _alertCtrl.add(SiteArrivalAlert(title: title, body: body, clientName: uniqueKey, phoneNumber: '', siteLocation: '', unitNumber: unitNumber, photoSource: photoSource));
    await SiteArrivalPushHelper.showArrivalPush(title: title, body: body, unitNumber: unitNumber, photoSource: photoSource);
  }

  Future<void> evaluateClients(List<Client> clients, {bool forceWebSource = false}) async {
    await _loadSeen();
    if (!_baselineReady) {
      final now = DateTime.now();
      for (final c in clients) {
        if (SiteArrivalDedupHelper.isIncompleteProfile(c)) continue;
        if (!SiteArrivalDedupHelper.isFreshArrival(c, forceWebSource: forceWebSource, now: now)) {
          final k = SiteArrivalDedupHelper.canonicalKey(c);
          if (k.isNotEmpty) _seenKeys.add(k);
        }
      }
      _baselineReady = true;
      await _saveSeen();
    }
    bool addedAny = false;
    for (final c in clients) {
      if (SiteArrivalDedupHelper.isIncompleteProfile(c)) continue;
      final key = SiteArrivalDedupHelper.canonicalKey(c);
      if (key.isEmpty || !_seenKeys.add(key)) continue;
      addedAny = true;
      final photo = c.clientSelfie.trim().isNotEmpty ? c.clientSelfie.trim() : ClientProfilePhotoLookupHelper.findProfilePhotoInMemory(c.unitNumber, c.phoneNumber);
      final title = SiteArrivalDedupHelper.formatTitle(c), body = SiteArrivalDedupHelper.formatBody(c), siteId = SiteArrivalDedupHelper.displaySiteId(c);
      if (!_alertCtrl.isClosed) {
        _alertCtrl.add(SiteArrivalAlert(title: title, body: body, clientName: c.clientName.trim(), phoneNumber: c.phoneNumber.trim(), siteLocation: c.siteLocation.trim(), unitNumber: siteId, photoSource: photo));
      }
      await SiteArrivalPushHelper.showArrivalPush(title: title, body: body, unitNumber: siteId, photoSource: photo);
    }
    if (addedAny) await _saveSeen();
  }

  @visibleForTesting
  void resetForTesting({bool baselineReady = false}) { _seenKeys.clear(); _prefsLoaded = true; _baselineReady = baselineReady; }

  Future<void> dispose() async { for (final s in _subs) { await s.cancel(); } _subs.clear(); }
}
