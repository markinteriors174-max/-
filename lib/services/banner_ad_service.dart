import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/banner_ad_item.dart';

class BannerAdService {
  static final BannerAdService instance = BannerAdService._init();
  BannerAdService._init();

  final CollectionReference _col = FirebaseFirestore.instance.collection('offer_banners');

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

  Future<List<BannerAdItem>> loadBanners() async {
    try {
      final snap = await _col.orderBy('createdAt', descending: true).get();
      if (snap.docs.isNotEmpty) {
        return snap.docs.map((d) => BannerAdItem.fromMap(d.id, d.data() as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint('Error loading offer banners: $e');
    }
    return [
      const BannerAdItem(
        id: 'default_1',
        mediaType: 'image',
        mediaUrl: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?q=80&w=800&auto=format&fit=crop',
        discountPercent: 15,
        title: 'Luxury Gypsum False Ceiling',
        subtitle: 'Special festive discount on premium cove lighting designs.',
      )
    ];
  }

  Stream<List<BannerAdItem>> streamBanners() {
    return _col.orderBy('createdAt', descending: true).snapshots().map((snap) {
      if (snap.docs.isEmpty) {
        return [
          const BannerAdItem(
            id: 'default_1',
            mediaType: 'image',
            mediaUrl: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?q=80&w=800&auto=format&fit=crop',
            discountPercent: 15,
            title: 'Luxury Gypsum False Ceiling',
            subtitle: 'Special festive discount on premium cove lighting designs.',
          )
        ];
      }
      return snap.docs.map((d) => BannerAdItem.fromMap(d.id, d.data() as Map<String, dynamic>)).toList();
    });
  }
}
