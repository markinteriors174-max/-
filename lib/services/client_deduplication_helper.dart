import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/client_model.dart';
import 'offline_firestore_guard.dart';

class ClientDeduplicationHelper {
  static final Set<String> _cleanedDocIds = <String>{};

  static String digits10(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    return d.length >= 10 ? d.substring(d.length - 10) : d;
  }

  static bool isDraftName(String name) {
    final u = name.trim().toUpperCase();
    return u.isEmpty || u == 'SITE DRAFT' || u == 'PCM SITE' || u == 'PCM SITE DRAFT' || u == 'PCM USER' || u == 'GOOGLE CLIENT';
  }

  static bool isTsOrSession(String unit) =>
      RegExp(r'#\s*PCM-\d{8}-\d{4}', caseSensitive: false).hasMatch(unit) || unit.toLowerCase().contains('google_');

  static int richnessScore(Client c) {
    int s = 0;
    if (c.totalContractAmount > 0) s += 1000;
    if (c.advanceReceived > 0) s += 500;
    if (c.clientSelfie.trim().isNotEmpty) s += 200;
    if (digits10(c.phoneNumber).length >= 8) s += 100;
    if (c.siteLocation.trim().isNotEmpty) s += 50;
    if ((c.email ?? '').trim().isNotEmpty) s += 20;
    if (c.unitNumber.trim().isNotEmpty && !isTsOrSession(c.unitNumber)) s += 12;
    if (!isDraftName(c.clientName)) s += 10;
    return s;
  }

  static bool isSamePerson(Client a, Client b) {
    final pA = digits10(a.phoneNumber), pB = digits10(b.phoneNumber);
    final nA = a.clientName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final nB = b.clientName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (pA.length >= 8 && pB.length >= 8) {
      if (pA != pB) return false;
      return isDraftName(nA) || isDraftName(nB) || nA == nB;
    }
    if (isDraftName(nA) || isDraftName(nB) || nA != nB) return false;
    final lA = a.siteLocation.trim().toLowerCase(), lB = b.siteLocation.trim().toLowerCase();
    if (lA.isNotEmpty && lB.isNotEmpty) return lA == lB || lA.contains(lB) || lB.contains(lA);
    return (a.totalContractAmount <= 0 && a.advanceReceived <= 0) || (b.totalContractAmount <= 0 && b.advanceReceived <= 0);
  }

  static Client mergePair(Client a, Client b) {
    final winner = richnessScore(a) >= richnessScore(b) ? a : b;
    final loser = identical(winner, a) ? b : a;
    return winner.copyWith(
      clientName: (!isDraftName(winner.clientName) || isDraftName(loser.clientName)) ? winner.clientName : loser.clientName,
      phoneNumber: digits10(winner.phoneNumber).length >= 8 ? winner.phoneNumber : (loser.phoneNumber.trim().isNotEmpty ? loser.phoneNumber : winner.phoneNumber),
      siteLocation: winner.siteLocation.trim().isNotEmpty ? winner.siteLocation : loser.siteLocation,
      clientSelfie: winner.clientSelfie.trim().isNotEmpty ? winner.clientSelfie : loser.clientSelfie,
      email: (winner.email ?? '').trim().isNotEmpty ? winner.email : loser.email,
      totalContractAmount: winner.totalContractAmount > 0 ? winner.totalContractAmount : loser.totalContractAmount,
      advanceReceived: winner.advanceReceived > 0 ? winner.advanceReceived : loser.advanceReceived,
      totalLaborCost: winner.totalLaborCost > 0 ? winner.totalLaborCost : loser.totalLaborCost,
    );
  }

  static bool isDummySampleSite(Client c) {
    final loc = c.siteLocation.trim().toLowerCase();
    if (loc.contains('arichalil') || loc.contains('eranjanikunnu')) return true;
    final hasPhone = digits10(c.phoneNumber).length >= 8;
    return isDraftName(c.clientName) && !hasPhone && (c.totalContractAmount == 30000 || c.totalContractAmount <= 0);
  }

  static List<Client> consolidate(List<Client> raw, {bool cleanCloud = false}) {
    final realOnly = <Client>[];
    final dummyDrops = <MapEntry<String, Client>>[];
    for (final c in raw) {
      if (isDummySampleSite(c)) {
        final id = c.id.replaceAll('#', '').trim();
        if (cleanCloud && id.isNotEmpty && _cleanedDocIds.add('dummy_$id')) dummyDrops.add(MapEntry(id, c));
      } else {
        realOnly.add(c);
      }
    }
    if (cleanCloud && dummyDrops.isNotEmpty) _cleanupGhosts(dummyDrops);
    if (realOnly.length <= 1) return realOnly;
    final sorted = List<Client>.from(realOnly)..sort((a, b) => richnessScore(b).compareTo(richnessScore(a)));
    final winners = <Client>[];
    for (final c in sorted) {
      final idx = winners.indexWhere((w) => isSamePerson(w, c));
      if (idx == -1) { winners.add(c); } else {
        final merged = mergePair(winners[idx], c);
        if (cleanCloud) queueGhostCleanup(winner: merged, loser: merged.id == c.id ? winners[idx] : c);
        winners[idx] = merged;
      }
    }
    winners.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return winners;
  }

  static void queueGhostCleanup({required Client winner, required Client loser}) {
    if (loser.totalContractAmount > 0 || loser.advanceReceived > 0) return;
    final loseId = loser.id.replaceAll('#', '').trim(), winId = winner.id.replaceAll('#', '').trim();
    if (loseId.isEmpty || loseId == winId || !_cleanedDocIds.add(loseId)) return;
    _cleanupGhosts([MapEntry(loseId, winner)]);
  }

  static Future<void> _cleanupGhosts(List<MapEntry<String, Client>> drops) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.shouldAttemptCloud()) return;
    final db = FirebaseFirestore.instance;
    for (final entry in drops) {
      final id = entry.key, winUnit = entry.value.unitNumber;
      for (final col in const ['clients', 'quotations', 'projects', 'registrations', 'client_profiles', 'submissions', 'clientPortalSites']) {
        try {
          await db.collection(col).doc(id).set({'isDeleted': true, 'is_deleted': true, 'mergedInto': winUnit, 'deletedAt': DateTime.now().toIso8601String()}, SetOptions(merge: true)).timeout(const Duration(seconds: 4));
        } catch (_) {}
      }
    }
  }
}
