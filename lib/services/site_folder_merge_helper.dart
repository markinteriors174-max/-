import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/client_model.dart';
import '../models/quotation.dart';

class SiteFolderMergeHelper {
  static const String _cacheKey = 'pcm_cached_site_folders_v1';

  static String _effectiveKey(Client client, String fallbackId) {
    final cleanDigitsPhone = client.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (cleanDigitsPhone.length >= 10) {
      final tail10 = cleanDigitsPhone.substring(cleanDigitsPhone.length - 10);
      return 'phone_$tail10';
    }
    if (client.unitNumber.isNotEmpty) return client.unitNumber;
    return fallbackId;
  }

  static bool _isDraftName(String name) {
    final u = name.trim().toUpperCase();
    return u.isEmpty || u == 'SITE DRAFT' || u == 'PCM SITE' || u == 'PCM SITE DRAFT';
  }

  static bool _isTimestampUnit(String unit) {
    return RegExp(r'#\s*PCM-\d{8}-\d{4}', caseSensitive: false).hasMatch(unit);
  }

  static void mergeClient(
    Map<String, Client> mergedMap,
    Client incoming,
    String fallbackId, {
    bool preferFinancial = false,
  }) {
    final key = _effectiveKey(incoming, fallbackId);
    if (key.isEmpty) return;

    final existing = mergedMap[key];
    if (existing == null) {
      mergedMap[key] = incoming;
      return;
    }

    final isDraftUnit = existing.unitNumber.isEmpty ||
        existing.unitNumber.contains('google_') ||
        _isTimestampUnit(existing.unitNumber);
    final hasLiveUnit = incoming.unitNumber.isNotEmpty && !_isTimestampUnit(incoming.unitNumber);
    final useIncomingTotal = (preferFinancial && incoming.totalContractAmount > 0) ||
        (existing.totalContractAmount <= 0 && incoming.totalContractAmount > 0);
    final useIncomingAdvance = (preferFinancial && incoming.advanceReceived > 0) ||
        (existing.advanceReceived <= 0 && incoming.advanceReceived > 0);

    mergedMap[key] = existing.copyWith(
      clientName: (_isDraftName(existing.clientName) && !_isDraftName(incoming.clientName))
          ? incoming.clientName
          : existing.clientName,
      phoneNumber: existing.phoneNumber.isEmpty ? incoming.phoneNumber : existing.phoneNumber,
      siteLocation: existing.siteLocation.isEmpty ? incoming.siteLocation : existing.siteLocation,
      unitNumber: (isDraftUnit && hasLiveUnit) ? incoming.unitNumber : existing.unitNumber,
      totalContractAmount: useIncomingTotal ? incoming.totalContractAmount : existing.totalContractAmount,
      advanceReceived: useIncomingAdvance ? incoming.advanceReceived : existing.advanceReceived,
      clientSelfie: existing.clientSelfie.isEmpty ? incoming.clientSelfie : existing.clientSelfie,
    );
  }

  static void mergeSnapshot(
    Map<String, Client> mergedMap,
    QuerySnapshot<Map<String, dynamic>>? snap, {
    bool preferFinancial = false,
  }) {
    if (snap == null) return;
    for (final doc in snap.docs) {
      if (!doc.exists) continue;
      final data = doc.data();
      if (data['isDeleted'] == true || data['is_deleted'] == true) continue;
      mergeClient(mergedMap, Client.fromMap(data, doc.id), doc.id, preferFinancial: preferFinancial);
    }
  }

  static void mergeLocalQuotations(Map<String, Client> mergedMap, List<Quotation> localQuotations) {
    for (final q in localQuotations) {
      final total = q.manualAmount > 0 ? q.manualAmount : q.totalAmount;
      final client = Client(
        id: q.unitNumber.isNotEmpty ? q.unitNumber : (q.id?.toString() ?? ''),
        clientName: q.clientName,
        phoneNumber: q.clientPhone,
        siteLocation: q.clientLocation,
        unitNumber: q.unitNumber,
        clientSelfie: '',
        totalContractAmount: total,
        advanceReceived: q.paidAmount,
        totalLaborCost: 0.0,
        latitude: q.latitude,
        longitude: q.longitude,
        status: q.projectStatus,
        createdAt: DateTime.now(),
        discount: q.discount,
      );
      mergeClient(mergedMap, client, client.id, preferFinancial: total > 0);
    }
  }

  static Future<List<Client>> loadCachedClients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return Client.fromMap(m, (m['id'] ?? m['unitNumber'] ?? '').toString());
      }).toList();
    } catch (e) {
      debugPrint('SiteFolderMergeHelper cache load notice: $e');
      return const [];
    }
  }

  static Future<void> saveCachedClients(List<Client> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = list.take(150).map((c) => {'id': c.id, ...c.toMap()}).toList();
      await prefs.setString(_cacheKey, jsonEncode(payload));
    } catch (_) {}
  }
}
