import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../../models/client_model.dart';
import '../../../services/client_service.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/safe_preferences.dart';
import 'client_site_photos_cloud_helper.dart';

class SiteAgentCommission {
  final String id, agentName, location, phone, updatedAt;
  final double percentage, amount;
  final bool isPaid;
  const SiteAgentCommission({required this.id, required this.agentName, this.location = '', this.phone = '', this.percentage = 0, this.amount = 0, this.isPaid = false, this.updatedAt = ''});
  Map<String, dynamic> toMap() => {'id': id, 'agentName': agentName, 'location': location, 'phone': phone, 'percentage': percentage, 'amount': amount, 'isPaid': isPaid, 'updatedAt': updatedAt};
  factory SiteAgentCommission.fromMap(Map<String, dynamic> m) => SiteAgentCommission(
        id: (m['id'] ?? 'ac_${m['agentName'].hashCode}').toString(),
        agentName: (m['agentName'] ?? '').toString(),
        location: (m['location'] ?? '').toString(),
        phone: (m['phone'] ?? '').toString(),
        percentage: (m['percentage'] as num?)?.toDouble() ?? 0.0,
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        isPaid: m['isPaid'] == true,
        updatedAt: (m['updatedAt'] ?? '').toString(),
      );
  SiteAgentCommission copyWith({bool? isPaid}) => SiteAgentCommission(id: id, agentName: agentName, location: location, phone: phone, percentage: percentage, amount: amount, isPaid: isPaid ?? this.isPaid, updatedAt: DateTime.now().toIso8601String());
}

class SiteWorkerShare {
  final String id, workerName, notes, updatedAt;
  final double percentage, amount;
  final bool isPaid;
  const SiteWorkerShare({required this.id, required this.workerName, this.percentage = 0, this.amount = 0, this.isPaid = false, this.notes = '', this.updatedAt = ''});
  Map<String, dynamic> toMap() => {'id': id, 'workerName': workerName, 'percentage': percentage, 'amount': amount, 'isPaid': isPaid, 'notes': notes, 'updatedAt': updatedAt};
  factory SiteWorkerShare.fromMap(Map<String, dynamic> m) => SiteWorkerShare(
        id: (m['id'] ?? 'ws_${m['workerName'].hashCode}').toString(),
        workerName: (m['workerName'] ?? '').toString(),
        percentage: (m['percentage'] as num?)?.toDouble() ?? 0.0,
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        isPaid: m['isPaid'] == true,
        notes: (m['notes'] ?? '').toString(),
        updatedAt: (m['updatedAt'] ?? '').toString(),
      );
  SiteWorkerShare copyWith({bool? isPaid}) => SiteWorkerShare(id: id, workerName: workerName, percentage: percentage, amount: amount, isPaid: isPaid ?? this.isPaid, notes: notes, updatedAt: DateTime.now().toIso8601String());
}

class SiteInternalShareService {
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static String _scopeId(Client c) {
    final norm = ClientService.normalizeUnitNumber(c.unitNumber).replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    return (norm.isNotEmpty && norm != 'PCM-') ? norm : ClientSitePhotosCloudHelper.cleanDocId(c.id);
  }
  static String _prefKey(Client c) => 'pcm_internal_share_${_scopeId(c)}_v1';

  static Future<Map<String, dynamic>> loadRaw(Client client) async {
    final prefs = await SafePreferences.getInstance();
    final raw = prefs?.getString(_prefKey(client));
    Map<String, dynamic> out = {};
    if (raw != null && raw.isNotEmpty) { try { out = Map<String, dynamic>.from(jsonDecode(raw) as Map); } catch (_) {} }
    if (out.isEmpty && Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        final doc = await FirebaseFirestore.instance.collection('site_internal_shares').doc(_scopeId(client)).get().timeout(const Duration(seconds: 4));
        if (doc.exists && doc.data() != null) { out = Map<String, dynamic>.from(doc.data()!); await prefs?.setString(_prefKey(client), jsonEncode(out)); }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) { OfflineFirestoreGuard.recordError('InternalShare.load', e); }
    }
    return out;
  }

  static List<SiteAgentCommission> parseAgents(Map<String, dynamic> raw) {
    final list = raw['agentCommissions'];
    if (list is List) return list.whereType<Map>().map((m) => SiteAgentCommission.fromMap(Map<String, dynamic>.from(m))).toList();
    final single = raw['agentCommission'];
    return single is Map ? [SiteAgentCommission.fromMap(Map<String, dynamic>.from(single))] : [];
  }

  static List<SiteWorkerShare> parseWorkers(Map<String, dynamic> raw) {
    final list = raw['workerShares'];
    if (list is List) return list.whereType<Map>().map((m) => SiteWorkerShare.fromMap(Map<String, dynamic>.from(m))).toList();
    final single = raw['workerShare'];
    return single is Map ? [SiteWorkerShare.fromMap(Map<String, dynamic>.from(single))] : [];
  }

  static Future<List<SiteAgentCommission>> loadAgentCommissions(Client c) async => parseAgents(await loadRaw(c));
  static Future<List<SiteWorkerShare>> loadWorkerShares(Client c) async => parseWorkers(await loadRaw(c));
  static bool? isAllAgentsPaid(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final list = parseAgents(raw);
    return list.isEmpty ? null : list.every((e) => e.isPaid);
  }
  static bool? isAllWorkersPaid(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final list = parseWorkers(raw);
    return list.isEmpty ? null : list.every((e) => e.isPaid);
  }

  static Future<void> _saveField(Client client, String key, dynamic val) async {
    final current = await loadRaw(client);
    current[key] = val;
    current['siteId'] = _scopeId(client);
    final prefs = await SafePreferences.getInstance();
    await prefs?.setString(_prefKey(client), jsonEncode(current));
    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        await FirebaseFirestore.instance.collection('site_internal_shares').doc(_scopeId(client)).set({...current, 'updatedAtServer': FieldValue.serverTimestamp()}, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) { OfflineFirestoreGuard.recordError('InternalShare.save', e); }
    }
    revision.value++;
  }

  static Future<void> saveAgentCommissions(Client c, List<SiteAgentCommission> list) => _saveField(c, 'agentCommissions', list.map((e) => e.toMap()).toList());
  static Future<void> saveWorkerShares(Client c, List<SiteWorkerShare> list) => _saveField(c, 'workerShares', list.map((e) => e.toMap()).toList());
}
