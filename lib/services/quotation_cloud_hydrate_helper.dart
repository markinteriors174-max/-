import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/quotation.dart';
import 'client_service.dart';
import 'firebase_boot_helper.dart';

class QuotationCloudHydrateHelper {
  static Set<String> buildCandidateIds(String projectId) {
    final trimmed = projectId.trim();
    if (trimmed.isEmpty) return const {};
    final cleanUnit = ClientService.normalizeUnitNumber(trimmed);
    final rawUnit = cleanUnit.replaceAll('#', '').trim();
    final baseNorm = cleanUnit.replaceFirst(RegExp(r'-V\d+$', caseSensitive: false), '').trim();
    final baseRaw = baseNorm.replaceAll('#', '').trim();
    final rawDigits = trimmed.replaceAll(RegExp(r'\D'), '');
    return {
      cleanUnit,
      trimmed,
      rawUnit,
      if (baseNorm.isNotEmpty) baseNorm,
      if (baseRaw.isNotEmpty) baseRaw,
      if (rawDigits.isNotEmpty) rawDigits,
      if (rawDigits.isNotEmpty) 'PCM-$rawDigits',
      if (rawDigits.isNotEmpty) '# PCM-$rawDigits',
    }.where((s) => s.trim().isNotEmpty).toSet();
  }

  static Future<void> mirrorQuotationToSiteCollections(
    FirebaseFirestore db,
    Quotation q,
    Map<String, dynamic> cloudPayload,
  ) async {
    await FirebaseBootHelper.ensureAuthSession();
    final cleanId = q.unitNumber.replaceAll('#', '').trim();
    final summaryPayload = {
      ...cloudPayload,
      'siteId': cleanId,
      'totalContract': q.totalAmount,
      'totalReceived': q.paidAmount,
      'balanceDue': q.balanceAmount,
    };
    for (final col in const ['projects', 'clients', 'site_folders']) {
      if (cleanId.isEmpty) continue;
      await db.collection(col).doc(cleanId).set(summaryPayload, SetOptions(merge: true)).catchError((e) {
        debugPrint('Mirror $col/$cleanId notice: $e');
      });
    }
  }

  static Future<Quotation?> fetchBestQuotationFromCloud(FirebaseFirestore db, String projectId) async {
    final ids = buildCandidateIds(projectId);
    if (ids.isEmpty) return null;
    final candidates = <Quotation>[];

    for (final col in const ['quotations', 'projects', 'site_folders', 'clients']) {
      for (final id in ids) {
        try {
          final doc = await db.collection(col).doc(id).get().timeout(const Duration(seconds: 4));
          if (doc.exists && doc.data() != null) candidates.add(Quotation.fromCloudMap(doc.data()!));
        } catch (_) {}
      }
      if (candidates.any((q) => q.items.isNotEmpty)) break;
    }

    if (!candidates.any((q) => q.items.isNotEmpty)) {
      for (final id in ids) {
        for (final field in const ['unitNumber', 'unit_number', 'siteId']) {
          try {
            final snap = await db.collection('quotations').where(field, isEqualTo: id).limit(2).get().timeout(const Duration(seconds: 4));
            for (final d in snap.docs) {
              candidates.add(Quotation.fromCloudMap(d.data()));
            }
          } catch (_) {}
        }
        if (candidates.any((q) => q.items.isNotEmpty)) break;
      }
    }

    if (!candidates.any((q) => q.items.isNotEmpty)) {
      for (final id in ids.where((s) => !s.contains('#'))) {
        try {
          final snap = await db.collection('sites').doc(id).collection('snapshots').get().timeout(const Duration(seconds: 4));
          for (final d in snap.docs) {
            candidates.add(Quotation.fromCloudMap(d.data()));
          }
        } catch (_) {}
      }
    }

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => b.items.length.compareTo(a.items.length));
    final best = candidates.first;
    if (best.items.isEmpty) return best;
    final richSummary = candidates.firstWhere((q) => q.payments.isNotEmpty || q.totalAmount > 0, orElse: () => best);
    return best.copyWith(
      payments: best.payments.isNotEmpty ? best.payments : richSummary.payments,
      totalAmount: best.totalAmount > 0 ? best.totalAmount : richSummary.totalAmount,
      paidAmount: best.paidAmount > 0 ? best.paidAmount : richSummary.paidAmount,
      discount: best.discount > 0 ? best.discount : richSummary.discount,
      includeWastage: best.includeWastage || richSummary.includeWastage,
    );
  }
}
