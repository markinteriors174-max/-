import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';
import 'rentals/rental_days_entry.dart';
import 'rentals/rental_days_tile.dart';

export 'rentals/rental_days_entry.dart';

class RentalDaysDialogHelper {
  static String _getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_rental_entries_$clean';
  }

  static Future<List<RentalDaysEntry>> loadRentalEntries(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getKey(unitNumber));
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => RentalDaysEntry.fromMap(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveRentalEntries(String unitNumber, List<RentalDaysEntry> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((i) => i.toMap()).toList());
      await prefs.setString(_getKey(unitNumber), raw);
      CustomerSyncService.instance.syncCustomFieldToCloud(unitNumber, 'rentalDaysEntries', items.map((i) => i.toMap()).toList()).catchError((_) {});
    } catch (_) {}
  }

  static void showRentalDialog(BuildContext context, Client client, VoidCallback onUpdated) async {
    List<RentalDaysEntry> entries = await loadRentalEntries(client.unitNumber);
    final itemCtrl = TextEditingController(text: 'Scaffolding / Equipment');
    final rateCtrl = TextEditingController(); final deductCtrl = TextEditingController(text: '0');
    final phoneCtrl = TextEditingController(); final upiCtrl = TextEditingController();
    DateTime startDate = DateTime.now().subtract(const Duration(days: 10)); DateTime endDate = DateTime.now(); bool excludeSundays = true;

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final double currentRate = double.tryParse(rateCtrl.text.trim()) ?? 0.0;
          final double combinedTotalAmount = entries.fold(0.0, (sum, e) => sum + e.netAmount);

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.85,
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('RENTAL DAYS TRACKER', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: AppColors.labelColor)), IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(ctx))]),
                  Container(
                    padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF86EFAC))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(controller: itemCtrl, decoration: AppStyles.inputDecoration('Item / Driver Name')),
                        const SizedBox(height: 6),
                        Row(children: [Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: AppStyles.inputDecoration('Phone / GPay'))), const SizedBox(width: 6), Expanded(child: TextField(controller: upiCtrl, decoration: AppStyles.inputDecoration('UPI ID (Optional)')))]),
                        const SizedBox(height: 6),
                        Row(children: [Expanded(child: OutlinedButton(onPressed: () async { final p = await showDatePicker(context: ctx, initialDate: startDate, firstDate: DateTime(2020), lastDate: DateTime(2030)); if (p != null) setSheetState(() => startDate = p); }, child: Text('Start: ${DateFormat('dd-MM-yy').format(startDate)}', style: const TextStyle(fontSize: 10.5)))), const SizedBox(width: 6), Expanded(child: OutlinedButton(onPressed: () async { final p = await showDatePicker(context: ctx, initialDate: endDate, firstDate: DateTime(2020), lastDate: DateTime(2030)); if (p != null) setSheetState(() => endDate = p); }, child: Text('End: ${DateFormat('dd-MM-yy').format(endDate)}', style: const TextStyle(fontSize: 10.5))))]),
                        Row(children: [Expanded(child: TextField(controller: deductCtrl, keyboardType: TextInputType.number, decoration: AppStyles.inputDecoration('Deduct Days'), onChanged: (_) => setSheetState(() {}))), const SizedBox(width: 6), Expanded(child: TextField(controller: rateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: AppStyles.inputDecoration('Daily Rate ₹'), onChanged: (_) => setSheetState(() {})))]),
                        const SizedBox(height: 6),
                        SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A)), icon: const Icon(Icons.add, color: Colors.white, size: 16), label: const Text('ADD RENTAL ITEM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5)), onPressed: () async {
                          final name = itemCtrl.text.trim();
                          if (name.isNotEmpty) {
                            entries.insert(0, RentalDaysEntry(id: DateTime.now().millisecondsSinceEpoch.toString(), itemName: name, dailyRate: currentRate, startDate: startDate, endDate: endDate, excludeSundays: excludeSundays, deductDays: int.tryParse(deductCtrl.text.trim()) ?? 0, phoneNumber: phoneCtrl.text.trim(), upiId: upiCtrl.text.trim()));
                            await saveRentalEntries(client.unitNumber, entries); itemCtrl.text = 'Scaffolding / Equipment'; rateCtrl.clear(); phoneCtrl.clear(); upiCtrl.clear(); setSheetState(() {}); onUpdated();
                          }
                        })),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: entries.length, separatorBuilder: (_, __) => const SizedBox(height: 6), itemBuilder: (context, idx) => RentalDaysTile(item: entries[idx], onDelete: () async { entries.removeAt(idx); await saveRentalEntries(client.unitNumber, entries); setSheetState(() {}); onUpdated(); })),
                  const SizedBox(height: 10),
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('COMBINED TOTAL:', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 11)), Text('₹${CalculatorUtils.formatIndianCurrency(combinedTotalAmount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF16A34A), fontSize: 16))])),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
