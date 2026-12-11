import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/client_model.dart';
import '../models/quotation.dart';
import 'client_deduplication_helper.dart';
import 'uncalculated_dummy_sanitizer.dart';

class SiteFolderMergeHelper {
  static const String _cacheKey = 'pcm_cached_site_folders_v1';

  static String _effectiveKey(Client client, String fallbackId) {
    final digits = ClientDeduplicationHelper.digits10(client.phoneNumber);
    final normName = client.clientName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (digits.length >= 8) {
      return ClientDeduplicationHelper.isDraftName(client.clientName) ? 'phone_$digits' : 'person_${digits}_$normName';
    }
    final normUnit = client.unitNumber.replaceAll('#', '').trim().toUpperCase();
    if (normUnit.isNotEmpty && normUnit != 'PCM-' && !normUnit.contains('GOOGLE_')) return 'unit_$normUnit';
    return client.unitNumber.isNotEmpty ? client.unitNumber : fallbackId;
  }

  static void mergeClient(Map<String, Client> mergedMap, Client incoming, String fallbackId, {bool preferFinancial = false}) {
    Client cur = incoming;
    final matchKeys = mergedMap.entries.where((e) => ClientDeduplicationHelper.isSamePerson(e.value, cur)).map((e) => e.key).toList();
    final exactKey = _effectiveKey(cur, fallbackId);
    if (exactKey.isNotEmpty && mergedMap.containsKey(exactKey) && !matchKeys.contains(exactKey)) matchKeys.add(exactKey);
    for (final k in matchKeys) {
      final existing = mergedMap.remove(k);
      if (existing == null) continue;
      final useIn = preferFinancial && cur.totalContractAmount > existing.totalContractAmount;
      final merged = ClientDeduplicationHelper.mergePair(useIn ? cur : existing, useIn ? existing : cur);
      ClientDeduplicationHelper.queueGhostCleanup(winner: merged, loser: merged.id == existing.id ? cur : existing);
      cur = merged;
    }
    final finalKey = _effectiveKey(cur, fallbackId);
    if (finalKey.isNotEmpty) mergedMap[finalKey] = cur;
  }

  static void mergeSnapshot(Map<String, Client> mergedMap, QuerySnapshot<Map<String, dynamic>>? snap, {bool preferFinancial = false}) {
    if (snap == null) return;
    for (final doc in snap.docs) {
      if (!doc.exists) continue;
      final data = doc.data();
      if (data['isDeleted'] == true || data['is_deleted'] == true) continue;
      mergeClient(mergedMap, UncalculatedDummySanitizer.sanitizeClientMap(data, doc.id, sourceCol: doc.reference.parent.id), doc.id, preferFinancial: preferFinancial);
    }
  }

  static void mergeLocalQuotations(Map<String, Client> mergedMap, List<Quotation> localQuotations) {
    for (final q in localQuotations) {
      final total = (q.items.isNotEmpty || q.manualAmount > 0) ? (q.manualAmount > 0 ? q.manualAmount : q.totalAmount) : 0.0;
      final client = Client(id: q.unitNumber.isNotEmpty ? q.unitNumber : (q.id?.toString() ?? ''), clientName: q.clientName, phoneNumber: q.clientPhone, siteLocation: q.clientLocation, unitNumber: q.unitNumber, clientSelfie: '', totalContractAmount: total, advanceReceived: q.paidAmount, totalLaborCost: 0.0, latitude: q.latitude, longitude: q.longitude, status: q.projectStatus, createdAt: DateTime.now(), discount: q.discount);
      mergeClient(mergedMap, client, client.id, preferFinancial: total > 0);
    }
  }

  static Future<List<Client>> loadCachedClients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = (jsonDecode(raw) as List).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return UncalculatedDummySanitizer.sanitizeClientMap(m, (m['id'] ?? m['unitNumber'] ?? '').toString());
      }).toList();
      return ClientDeduplicationHelper.consolidate(decoded);
    } catch (e) { debugPrint('SiteFolderMergeHelper cache load notice: $e'); return const []; }
  }

  static Future<void> saveCachedClients(List<Client> list, {bool cleanCloud = true}) async {
    try {
      final consolidated = ClientDeduplicationHelper.consolidate(list, cleanCloud: cleanCloud);
      final prefs = await SharedPreferences.getInstance();
      final payload = consolidated.take(150).map((c) => {'id': c.id, ...c.toMap()}).toList();
      await prefs.setString(_cacheKey, jsonEncode(payload));
    } catch (_) {}
  }
}
