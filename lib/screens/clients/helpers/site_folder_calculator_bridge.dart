import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/client_model.dart';
import '../../../models/quotation.dart';
import '../../../services/client_service.dart';
import '../../../utils/pcm_math_engine.dart';
import '../../calculator/project_edit_controller.dart';
import '../../home/gallery/gallery_site_link_service.dart';
import 'client_site_photo_entry.dart';
import 'client_site_photo_group_helper.dart';
import 'site_quotation_hydrator.dart';

class SiteFolderCalculatorBridge {
  static String _stripRoom(String raw) =>
      ClientSitePhotoGroupHelper.normalizeRoomKey(raw).replaceFirst(RegExp(r'^room\s*\d+\s*-\s*'), '').trim();

  static QuotationItem buildItemFromPhotoEntry(ClientSitePhotoEntry entry) {
    final isFt = entry.unitLabel.toLowerCase().contains('ft');
    final unit = isFt ? 'Feet' : 'Meters';
    final l = entry.length > 0 ? entry.length : 1.0;
    final w = entry.width > 0 ? entry.width : 1.0;
    final sqft = PcmMathEngine.calculateAreaSqFt(length: l, width: w, quantity: 1, unit: unit);
    final rate = entry.rate > 0 ? entry.rate : (sqft > 0 && entry.amount > 0 ? entry.amount / sqft : 0.0);
    final hasCove = entry.designs.any((d) => d.label.toLowerCase().contains('cove'));
    final hasCentral = entry.designs.any((d) => d.label.toLowerCase().contains('center') || d.label.toLowerCase().contains('central'));
    final coveRate = entry.designs.where((d) => d.label.toLowerCase().contains('cove')).map((d) => d.rate).firstOrNull ?? 0.0;
    final centralRate = entry.designs.where((d) => d.label.toLowerCase().contains('center') || d.label.toLowerCase().contains('central')).map((d) => d.rate).firstOrNull ?? 0.0;
    final cleanRoom = entry.roomName.replaceFirst(RegExp(r'^Room\s+\d+\s*-\s*', caseSensitive: false), '').trim();
    final roomNo = RegExp(r'^Room\s+(\d+)', caseSensitive: false).firstMatch(entry.roomName)?.group(1) ?? '1';
    final calcAmt = entry.amount > 0 ? entry.amount : PcmMathEngine.calculateAmount(areaSqFt: sqft, rate: rate);
    return QuotationItem(
      roomName: cleanRoom.isNotEmpty ? cleanRoom : 'Living Room',
      ceilingType: hasCentral ? 'Center Design' : (hasCove ? 'Cove Design' : 'Plain Design'),
      unit: unit,
      length: l,
      width: w,
      height: 0,
      quantity: 1,
      area: l * w,
      rate: rate,
      amount: calcAmt,
      roomNumber: roomNo,
      hasCove: hasCove,
      coveRate: coveRate,
      hasCentralDesign: hasCentral,
      centralRate: centralRate,
      sheetName: entry.boardName.isNotEmpty ? entry.boardName : null,
      brandName: entry.boardName.isNotEmpty ? entry.boardName : null,
    );
  }

  static Future<Quotation> buildEditableQuotation(Client client, ClientSitePhotoEntry entry) async {
    final loaded = await GallerySiteLinkService.loadClientQuotation(client);
    final existing = (loaded != null && loaded.items.isNotEmpty)
        ? loaded
        : await SiteQuotationHydrator.hydrateForClient(client, initialQuotation: loaded);
    final photoItem = buildItemFromPhotoEntry(entry);
    final unitNum = ClientService.normalizeUnitNumber(client.unitNumber);
    if (existing.items.isNotEmpty || existing.totalAmount > 0 || existing.id != null) {
      final targetBase = _stripRoom(photoItem.roomName);
      final items = List<QuotationItem>.from(existing.items);
      final firstIdx = items.indexWhere((it) => _stripRoom(it.roomName) == targetBase);
      if (firstIdx != -1) {
        items.removeWhere((it) => _stripRoom(it.roomName) == targetBase);
        items.insert(firstIdx.clamp(0, items.length), photoItem);
      } else {
        items.add(photoItem);
      }
      final sum = items.fold<double>(0.0, (s, it) => s + it.amount);
      return existing.copyWith(items: items, totalAmount: sum, manualAmount: sum, balanceAmount: sum - existing.paidAmount);
    }
    return Quotation(
      unitNumber: unitNum,
      clientName: client.clientName,
      clientPhone: client.phoneNumber,
      clientLocation: client.siteLocation,
      locationFolder: client.siteLocation,
      date: DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()),
      totalAmount: photoItem.amount,
      paidAmount: client.advanceReceived,
      balanceAmount: photoItem.amount - client.advanceReceived,
      manualAmount: photoItem.amount,
      items: [photoItem],
      materials: const [],
      rentals: const [],
      payments: const [],
      projectStatus: client.status,
    );
  }

  static Future<void> openPhotoInCalculator(BuildContext context, {required Client client, required ClientSitePhotoEntry entry}) async {
    final q = await buildEditableQuotation(client, entry);
    if (!context.mounted) return;
    await ProjectEditController.openCalculatorEditPageForSite(context, client: client, quotation: q, isEditing: true);
  }
}
