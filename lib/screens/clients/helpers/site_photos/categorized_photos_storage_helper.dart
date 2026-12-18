import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/client_service.dart';
import 'categorized_photo_item.dart';

class CategorizedPhotosStorageHelper {
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static String _key(String unit) => 'cat_photos_${ClientService.normalizeUnitNumber(unit)}';

  static Future<List<CategorizedPhotoItem>> loadPhotos(String unitNumber) async {
    final norm = ClientService.normalizeUnitNumber(unitNumber);
    final prefs = await SharedPreferences.getInstance();
    List<CategorizedPhotoItem> list = [];

    final cached = prefs.getString(_key(norm));
    if (cached != null && cached.isNotEmpty) {
      try {
        final List decoded = jsonDecode(cached);
        list = decoded.map((m) => CategorizedPhotoItem.fromMap(Map<String, dynamic>.from(m))).toList();
      } catch (e) {
        debugPrint('Error reading cached categorized photos: $e');
      }
    }

    if (Firebase.apps.isNotEmpty) {
      try {
        final doc = await FirebaseFirestore.instance.collection('site_categorized_photos').doc(norm).get();
        if (doc.exists && doc.data() != null && doc.data()!['items'] is List) {
          final List cloudItems = doc.data()!['items'];
          list = cloudItems.map((m) => CategorizedPhotoItem.fromMap(Map<String, dynamic>.from(m))).toList();
          await prefs.setString(_key(norm), jsonEncode(list.map((e) => e.toMap()).toList()));
        }
      } catch (e) {
        debugPrint('Firestore categorized photos read error: $e');
      }
    }
    return list;
  }

  static Future<void> savePhotos(String unitNumber, List<CategorizedPhotoItem> items) async {
    final norm = ClientService.normalizeUnitNumber(unitNumber);
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => e.toMap()).toList();
    await prefs.setString(_key(norm), jsonEncode(jsonList));

    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseFirestore.instance.collection('site_categorized_photos').doc(norm).set({
          'unitNumber': norm,
          'items': jsonList,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Firestore categorized photos save error: $e');
      }
    }
    revision.value++;
  }
}
