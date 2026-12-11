import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/promo_banner_model.dart';
import 'offline_firestore_guard.dart';
import 'public_ads_cloud_sync_helper.dart';
import 'safe_preferences.dart';

class PromoBannerService {
  static final PromoBannerService instance = PromoBannerService._internal();
  PromoBannerService._internal();
  static const String _storageKey = 'pcm_promotional_banners_v1';
  List<PromoBannerModel> _banners = [];

  List<PromoBannerModel> get banners => _banners;
  List<PromoBannerModel> get activeBanners => _banners.where((b) => b.isActive).toList();

  Future<List<PromoBannerModel>> loadBanners() async {
    try {
      final raw = (await SafePreferences.getInstance())?.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _banners = (jsonDecode(raw) as List).map((e) => PromoBannerModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        if (_banners.isNotEmpty) return _banners;
      }
    } catch (e) { if (kDebugMode) debugPrint('Error loading promo banners: $e'); }
    _banners = [
      const PromoBannerModel(id: 'banner_1', tag: 'PCM WAYANAD SPECIAL', title: 'New Residential Project Live Now', subtitle: 'Track your ceiling & gypsum progress in real-time.', actionText: 'EXPLORE NOW'),
      const PromoBannerModel(id: 'banner_2', tag: 'DISCOUNT OFFER', title: 'Premium Gyproc Material Offer', subtitle: 'Get 10% off on Saint-Gobain Gyproc ceiling packages.', actionText: 'GET QUOTE'),
    ];
    await saveBanners(_banners, syncCloud: false);
    return _banners;
  }

  Future<void> saveBanners(List<PromoBannerModel> newBanners, {bool syncCloud = true}) async {
    _banners = List.from(newBanners);
    try { await (await SafePreferences.getInstance())?.setString(_storageKey, jsonEncode(_banners.map((b) => b.toJson()).toList())); } catch (_) {}
    if (syncCloud) await syncBannersToFirestore();
  }

  Future<void> addBanner(PromoBannerModel banner) async {
    _banners = [banner, ..._banners.where((b) => b.id != banner.id)];
    await saveBanners(_banners, syncCloud: false);
    await PublicAdsCloudSyncHelper.publishAdMap(banner.id, banner.toJson());
  }

  Future<void> updateBanner(PromoBannerModel updated) async {
    final idx = _banners.indexWhere((b) => b.id == updated.id);
    if (idx != -1) { _banners[idx] = updated; } else { _banners = [updated, ..._banners]; }
    await saveBanners(_banners, syncCloud: false);
    await PublicAdsCloudSyncHelper.publishAdMap(updated.id, updated.toJson());
  }

  Future<void> deleteBanner(String id) async {
    _banners.removeWhere((b) => b.id == id);
    await saveBanners(_banners, syncCloud: false);
    await PublicAdsCloudSyncHelper.deleteAdEverywhere(id);
  }

  Future<bool> syncBannersToFirestore() async {
    try {
      for (final b in _banners) { await PublicAdsCloudSyncHelper.publishAdMap(b.id, b.toJson()); }
      if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
        await FirebaseFirestore.instance.collection('settings').doc('banners').set({'banners': _banners.map((b) => b.toJson()).toList(), 'updatedAt': FieldValue.serverTimestamp(), 'updatedAtIso': DateTime.now().toIso8601String()}, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
      }
      return true;
    } catch (e) { if (kDebugMode) debugPrint('Error syncing site ads to Firestore: $e'); return false; }
  }
}
