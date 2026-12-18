import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/client_service.dart';
import 'extra_work_item.dart';

class ExtraWorkStorageHelper {
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static String _key(String unit) => 'extra_work_${ClientService.normalizeUnitNumber(unit)}';

  static double computeApprovedTotal(List<ExtraWorkItem> items) {
    return items.where((e) => e.isApproved).fold(0.0, (tot, e) => tot + e.amount);
  }

  static Future<List<ExtraWorkItem>> loadExtraWork(String unitNumber) async {
    final norm = ClientService.normalizeUnitNumber(unitNumber);
    final prefs = await SharedPreferences.getInstance();
    List<ExtraWorkItem> list = [];

    final cached = prefs.getString(_key(norm));
    if (cached != null && cached.isNotEmpty) {
      try {
        final List decoded = jsonDecode(cached);
        list = decoded.map((m) => ExtraWorkItem.fromMap(Map<String, dynamic>.from(m))).toList();
      } catch (e) {
        debugPrint('Error reading extra work cache: $e');
      }
    }

    if (Firebase.apps.isNotEmpty) {
      try {
        final doc = await FirebaseFirestore.instance.collection('site_extra_work').doc(norm).get();
        if (doc.exists && doc.data() != null && doc.data()!['items'] is List) {
          final List cloudItems = doc.data()!['items'];
          list = cloudItems.map((m) => ExtraWorkItem.fromMap(Map<String, dynamic>.from(m))).toList();
          await prefs.setString(_key(norm), jsonEncode(list.map((e) => e.toMap()).toList()));
        }
      } catch (e) {
        debugPrint('Firestore extra work read error: $e');
      }
    }
    return list;
  }

  static Future<void> saveExtraWork(String unitNumber, List<ExtraWorkItem> items) async {
    final norm = ClientService.normalizeUnitNumber(unitNumber);
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => e.toMap()).toList();
    await prefs.setString(_key(norm), jsonEncode(jsonList));

    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseFirestore.instance.collection('site_extra_work').doc(norm).set({
          'unitNumber': norm,
          'items': jsonList,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Firestore extra work save error: $e');
      }
    }
    revision.value++;
  }
}
