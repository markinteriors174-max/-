import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../../../models/client_model.dart';
import '../../../models/quotation.dart';
import '../../../services/client_service.dart';
import '../../../services/customer_sync_service.dart';
import '../../../services/database_service.dart';
import '../../../services/frozen_quotation_snapshot_service.dart';
import '../../../services/web_quotation_cache_helper.dart';
import 'client_site_photos_service.dart';
import 'site_folder_calculator_bridge.dart';

class SiteQuotationHydrator {
  static Future<Quotation> hydrateForClient(Client client, {Quotation? initialQuotation}) async {
    final cleanUnit = ClientService.normalizeUnitNumber(client.unitNumber);
    final baseUnit = cleanUnit.replaceFirst(RegExp(r'-V\d+$', caseSensitive: false), '').trim();
    final candidates = <Quotation>[if (initialQuotation != null) initialQuotation];

    void addIfValid(Quotation? q) {
      if (q != null) candidates.add(q);
    }

    try {
      addIfValid(await DatabaseService.instance.getQuotationByProjectIdOrUnit(cleanUnit, altUnit: client.id, clientPhone: client.phoneNumber).timeout(const Duration(seconds: 4)));
    } catch (e) {
      debugPrint('SiteQuotationHydrator local lookup notice: $e');
    }

    if (!candidates.any((q) => q.items.isNotEmpty)) {
      for (final q in await WebQuotationCacheHelper.loadAll()) {
        final qUnit = ClientService.normalizeUnitNumber(q.unitNumber);
        if (qUnit == cleanUnit || (baseUnit.isNotEmpty && qUnit == baseUnit) || qUnit == client.id) candidates.add(q);
      }
    }

    if (!candidates.any((q) => q.items.isNotEmpty)) {
      for (final unit in {cleanUnit, if (baseUnit.isNotEmpty) baseUnit}) {
        final snaps = await FrozenQuotationSnapshotService.loadSnapshots(unit, fetchCloud: true);
        for (final s in snaps) {
          candidates.add(FrozenQuotationSnapshotService.toQuotation(s));
        }
      }
    }

    if (!candidates.any((q) => q.items.isNotEmpty)) {
      for (final target in {cleanUnit, client.unitNumber, client.id, if (baseUnit.isNotEmpty) baseUnit}) {
        if (target.trim().isEmpty) continue;
        final cloudQ = await CustomerSyncService.instance.getQuotationFromCloud(target);
        if (cloudQ != null) {
          candidates.add(cloudQ);
          if (cloudQ.items.isNotEmpty) break;
        }
      }
    }

    Quotation best = _pickBest(candidates, client, cleanUnit);

    if (best.items.isEmpty) {
      try {
        final items = await DatabaseService.instance.getQuotationItems(cleanUnit, altUnit: client.id, clientPhone: client.phoneNumber, clientName: client.clientName, quotationId: best.id).timeout(const Duration(seconds: 3), onTimeout: () => const []);
        if (items.isNotEmpty) best = best.copyWith(items: items);
      } catch (_) {}
    }

    if (best.items.isEmpty) {
      try {
        final roomEntries = (await ClientSitePhotosService.loadPhotosForClient(client)).where((e) => !e.isSiteProgress && (e.width > 0 || e.length > 0 || e.amount > 0)).toList();
        if (roomEntries.isNotEmpty) {
          final items = roomEntries.map(SiteFolderCalculatorBridge.buildItemFromPhotoEntry).toList();
          best = best.copyWith(items: items);
        }
      } catch (_) {}
    }

    if (best.items.isNotEmpty) {
      await WebQuotationCacheHelper.upsert(best);
      if ((best.id == null || best.id == 0) && !kIsWeb) {
        try {
          final newId = await DatabaseService.instance.saveFullQuotation(best, syncCloud: false);
          best = best.copyWith(id: newId);
        } catch (_) {}
      }
    }
    return best;
  }

  static Quotation _pickBest(List<Quotation> list, Client client, String cleanUnit) {
    if (list.isEmpty) {
      return Quotation(
        unitNumber: cleanUnit, clientName: client.clientName, clientPhone: client.phoneNumber,
        clientLocation: client.siteLocation, locationFolder: client.siteLocation,
        date: DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()),
        totalAmount: client.totalContractAmount, paidAmount: client.advanceReceived,
        balanceAmount: client.balanceDue, manualAmount: client.totalContractAmount,
        items: const [], discount: client.discount, projectStatus: client.status,
        payments: client.advanceReceived > 0 ? [PaymentRecord(description: 'Advance Received', amount: client.advanceReceived, date: DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()))] : const [],
      );
    }
    list.sort((a, b) => b.items.length.compareTo(a.items.length));
    final top = list.first;
    return top.copyWith(
      unitNumber: top.unitNumber.isNotEmpty ? top.unitNumber : cleanUnit,
      clientName: top.clientName.isNotEmpty && top.clientName != 'SITE DRAFT' ? top.clientName : client.clientName,
      clientPhone: top.clientPhone.isNotEmpty ? top.clientPhone : client.phoneNumber,
      clientLocation: top.clientLocation.isNotEmpty ? top.clientLocation : client.siteLocation,
      paidAmount: top.paidAmount > 0 ? top.paidAmount : client.advanceReceived,
      discount: top.discount > 0 ? top.discount : client.discount,
      payments: top.payments.isNotEmpty ? top.payments : (client.advanceReceived > 0 ? [PaymentRecord(description: 'Advance Received', amount: client.advanceReceived, date: top.date)] : const []),
    );
  }
}
