import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/client_model.dart';
import 'offline_firestore_guard.dart';

class UncalculatedDummySanitizer {
  static final Set<String> _cleanedCloudKeys = <String>{};

  static bool _isDummyAmount(dynamic val) {
    final n = val is num ? val.toDouble() : double.tryParse('${val ?? ''}') ?? 0.0;
    return (n - 125000.0).abs() < 0.5;
  }

  static bool hasAdminCalculation(Map<String, dynamic> map) {
    if (map['adminCalculated'] == true || map['hasAdminQuote'] == true) return true;
    for (final k in const ['rooms', 'items', 'roomPhotos', 'roomPhotoRefs', 'appliedTiers']) {
      if (map[k] is List && (map[k] as List).isNotEmpty) return true;
      if (map[k] is Map && (map[k] as Map).isNotEmpty) return true;
    }
    final manual = (map['manualAmount'] as num?)?.toDouble() ?? 0.0;
    return manual > 0;
  }

  static bool isStaleUncalculatedDummy(Map<String, dynamic> map) {
    if (hasAdminCalculation(map)) return false;
    return _isDummyAmount(map['total_contract_amount']) ||
        _isDummyAmount(map['totalContractAmount']) ||
        _isDummyAmount(map['totalAmount']) ||
        _isDummyAmount(map['total_amount']) ||
        _isDummyAmount(map['totalSpent']) ||
        _isDummyAmount(map['balance_due']);
  }

  static Client sanitizeClientMap(Map<String, dynamic> rawMap, String docId, {String? sourceCol}) {
    final client = Client.fromMap(rawMap, docId);
    if (!isStaleUncalculatedDummy(rawMap) && (client.totalContractAmount - 125000.0).abs() >= 0.5) {
      return client;
    }
    if (hasAdminCalculation(rawMap)) return client;
    if (sourceCol != null && docId.isNotEmpty) _cleanupCloudDoc(sourceCol, docId);
    return client.copyWith(totalContractAmount: 0.0, advanceReceived: 0.0, discount: 0.0, status: client.status == 'inProgress' ? 'Pending' : client.status);
  }

  static void _cleanupCloudDoc(String col, String docId) {
    final key = '$col/$docId';
    if (!_cleanedCloudKeys.add(key)) return;
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.shouldAttemptCloud()) return;
    FirebaseFirestore.instance.collection(col).doc(docId).set({
      'total_contract_amount': 0.0, 'totalContractAmount': 0.0,
      'totalAmount': 0.0, 'total_amount': 0.0, 'totalSpent': 0.0,
      'advance_received': 0.0, 'paidAmount': 0.0,
      'balance_due': 0.0, 'balanceDue': 0.0, 'progressPercentage': 0.0,
    }, SetOptions(merge: true)).catchError((_) {});
  }
}
