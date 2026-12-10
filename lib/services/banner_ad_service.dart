import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/banner_ad_item.dart';
import 'offline_firestore_guard.dart';
import 'shared_firestore_streams.dart';

class BannerAdService {
  static final BannerAdService instance = BannerAdService._init();
  BannerAdService._init();

  CollectionReference get _col => FirebaseFirestore.instance.collection('offer_banners');

  Future<void> addBanner(BannerAdItem item, {Uint8List? mediaBytes, String? fileName}) async {
    try {
      String finalUrl = item.mediaUrl;
      if (mediaBytes != null && mediaBytes.isNotEmpty) {
        final mime = item.mediaType == 'video' ? 'video/mp4' : 'image/png';
        final base64Str = base64Encode(mediaBytes);
        finalUrl = 'data:$mime;base64,$base64Str';
      }

      final docRef = _col.doc(item.id.isNotEmpty ? item.id : null);
      await docRef.set({
        'id': docRef.id,
        'mediaType': item.mediaType,
        'mediaUrl': finalUrl,
        'discountPercent': item.discountPercent,
        'title': item.title,
        'subtitle': item.subtitle,
        'isActive': item.isActive,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding banner to Firestore: $e');
    }
  }

  Future<void> deleteBanner(String id) async {
    try {
      await _col.doc(id).delete();
    } catch (e) {
      debugPrint('Error deleting banner from Firestore: $e');
    }
  }

  static const BannerAdItem _defaultBanner = BannerAdItem(
    id: 'default_1',
    mediaType: 'image',
    mediaUrl: 'assets/images/luxury_hall.jpg',
    discountPercent: 15,
    title: 'Luxury Gypsum False Ceiling',
    subtitle: 'Special festive discount on premium cove lighting designs.',
  );

  static const BannerAdItem defaultBanner = _defaultBanner;

  List<BannerAdItem> _cachedBanners = const [_defaultBanner];

  Future<List<BannerAdItem>> loadBanners() async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.shouldAttemptCloud()) {
      return _cachedBanners;
    }
    try {
      final snap = await _col
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 6));
      if (snap.docs.isNotEmpty) {
        _cachedBanners = snap.docs
            .map((d) => BannerAdItem.fromMap(d.id, d.data() as Map<String, dynamic>))
            .toList();
        return _cachedBanners;
      }
    } catch (e) {
      debugPrint('Error loading offer banners: $e');
    }
    return _cachedBanners;
  }

  Stream<List<BannerAdItem>> streamBanners() {
    if (Firebase.apps.isEmpty) {
      return Stream.value(const [_defaultBanner]);
    }
    return SharedFirestoreStreams.collectionStream('offer_banners').map((snap) {
      if (snap.docs.isEmpty) return const [_defaultBanner];
      final list = snap.docs.map((d) => BannerAdItem.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => b.id.compareTo(a.id));
      _cachedBanners = list;
      return list;
    });
  }
}
