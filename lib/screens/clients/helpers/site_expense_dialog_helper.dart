import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';
import 'expenses/site_expense_item.dart';
import 'expenses/site_expense_tile.dart';

export 'expenses/site_expense_item.dart';

class SiteExpenseDialogHelper {
  static String _getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_expenses_$clean';
  }

  static Future<List<SiteExpenseItem>> loadExpenses(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getKey(unitNumber));
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => SiteExpenseItem.fromMap(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveExpenses(String unitNumber, List<SiteExpenseItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((i) => i.toMap()).toList());
      await prefs.setString(_getKey(unitNumber), raw);
      CustomerSyncService.instance.syncCustomFieldToCloud(unitNumber, 'siteExpenses', items.map((i) => i.toMap()).toList()).catchError((_) {});
    } catch (_) {}
  }

  static void showExpenseDialog(BuildContext context, Client client, VoidCallback onUpdated) async {
    final descCtrl = TextEditingController(); final amountCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(); final upiCtrl = TextEditingController();
    List<SiteExpenseItem> items = await loadExpenses(client.unitNumber);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final double totalExpenses = items.fold(0.0, (sum, i) => sum + i.amount);

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.85,
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('SITE EXPENSES (ചെലവ് കണക്ക്)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.labelColor)), IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(ctx))]),
                Row(children: [Expanded(flex: 2, child: TextField(controller: descCtrl, decoration: AppStyles.inputDecoration('Expense / Shop Name'))), const SizedBox(width: 6), Expanded(flex: 1, child: TextField(controller: amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: AppStyles.inputDecoration('Amount (₹)')))]),
                const SizedBox(height: 6),
                Row(children: [Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: AppStyles.inputDecoration('Phone / GPay'))), const SizedBox(width: 6), Expanded(child: TextField(controller: upiCtrl, decoration: AppStyles.inputDecoration('UPI ID (Optional)')))]),
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)), icon: const Icon(Icons.add, color: Colors.white, size: 18), label: const Text('ADD EXPENSE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)), onPressed: () async {
                  final name = descCtrl.text.trim(); final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                  if (name.isNotEmpty && amt > 0) {
                    items.insert(0, SiteExpenseItem(id: DateTime.now().millisecondsSinceEpoch.toString(), description: name, amount: amt, date: DateFormat('dd-MM-yyyy').format(DateTime.now()), phoneNumber: phoneCtrl.text.trim(), upiId: upiCtrl.text.trim()));
                    await saveExpenses(client.unitNumber, items); descCtrl.clear(); amountCtrl.clear(); phoneCtrl.clear(); upiCtrl.clear(); setSheetState(() {}); onUpdated();
                  }
                })),
                const SizedBox(height: 8),
                Expanded(child: items.isEmpty ? const Center(child: Text('No expenses recorded for this site yet.')) : ListView.separated(itemCount: items.length, separatorBuilder: (_, __) => const Divider(height: 1), itemBuilder: (context, idx) => SiteExpenseTile(item: items[idx], onDelete: () async { items.removeAt(idx); await saveExpenses(client.unitNumber, items); setSheetState(() {}); onUpdated(); }))),
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(8)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('TOTAL EXPENSE:', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF991B1B), fontSize: 12)), Text('₹${CalculatorUtils.formatIndianCurrency(totalExpenses)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFDC2626), fontSize: 15))])),
              ],
            ),
          );
        },
      ),
    );
  }
}
