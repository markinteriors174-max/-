import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/banner_ad_item.dart';
import 'offline_firestore_guard.dart';
import 'public_ads_cloud_sync_helper.dart';

class BannerAdService {
  static final BannerAdService instance = BannerAdService._init();
  BannerAdService._init();

  static const BannerAdItem defaultBanner = BannerAdItem(
    id: 'default_1', mediaType: 'image', mediaUrl: 'assets/images/luxury_hall.jpg',
    discountPercent: 15, title: 'Luxury Gypsum False Ceiling',
    subtitle: 'Special festive discount on premium cove lighting designs.',
  );

  List<BannerAdItem> _cachedBanners = const [];

  Future<void> addBanner(BannerAdItem item, {Uint8List? mediaBytes, String? fileName}) async {
    try {
      String finalUrl = item.mediaUrl;
      if (mediaBytes != null && mediaBytes.isNotEmpty) {
        final mime = item.mediaType == 'video' ? 'video/mp4' : 'image/png';
        finalUrl = 'data:$mime;base64,${base64Encode(mediaBytes)}';
      }
      final docId = item.id.trim().isNotEmpty ? item.id.trim() : 'ad_${DateTime.now().millisecondsSinceEpoch}';
      final payload = {'id': docId, 'mediaType': item.mediaType, 'mediaUrl': finalUrl, 'discountPercent': item.discountPercent, 'title': item.title, 'subtitle': item.subtitle, 'isActive': item.isActive, 'updatedAtIso': DateTime.now().toIso8601String()};
      await PublicAdsCloudSyncHelper.publishAdMap(docId, payload);
    } catch (e) { debugPrint('Error adding banner to Firestore: $e'); }
  }

  Future<void> deleteBanner(String id) => PublicAdsCloudSyncHelper.deleteAdEverywhere(id);

  Future<List<BannerAdItem>> loadBanners() async {
    final local = (await PublicAdsCloudSyncHelper.loadCachedAds()).map((m) => BannerAdItem.fromMap(m['id'].toString(), m)).toList();
    if (local.isNotEmpty) _cachedBanners = local;
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.shouldAttemptCloud()) {
      final merged = <String, BannerAdItem>{for (final b in local) b.id: b};
      for (final col in PublicAdsCloudSyncHelper.adCollections) {
        try {
          final snap = await FirebaseFirestore.instance.collection(col).get().timeout(const Duration(seconds: 5));
          for (final d in snap.docs) { final n = PublicAdsCloudSyncHelper.normalizeAdMap(d.data(), d.id); merged[d.id] = BannerAdItem.fromMap(d.id, n); }
        } catch (_) {}
      }
      if (merged.isNotEmpty) { _cachedBanners = merged.values.toList(); return _cachedBanners; }
    }
    return _cachedBanners;
  }

  Stream<List<BannerAdItem>> streamBanners() => PublicAdsCloudSyncHelper.watchPublicAds().map((rows) {
        final list = rows.map((m) => BannerAdItem.fromMap(m['id'].toString(), m)).toList();
        if (list.isNotEmpty) _cachedBanners = list;
        return list;
      });
}
