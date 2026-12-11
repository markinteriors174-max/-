import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';

class SiteExpenseItem {
  final String id;
  final String description;
  final double amount;
  final String date;

  SiteExpenseItem({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'amount': amount,
        'date': date,
      };

  factory SiteExpenseItem.fromMap(Map<String, dynamic> map) => SiteExpenseItem(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        description: map['description'] ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
      );
}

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
      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'siteExpenses',
        items.map((i) => i.toMap()).toList(),
      ).catchError((_) {});
    } catch (_) {}
  }

  static void showExpenseDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    List<SiteExpenseItem> items = await loadExpenses(client.unitNumber);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final double totalExpenses = items.fold(0.0, (sum, i) => sum + i.amount);

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.receipt_long, color: Color(0xFFDC2626), size: 22),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'SITE EXPENSES (ചെലവ് കണക്ക്)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: AppColors.labelColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Text('Internal contractor expense tracking (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: descCtrl,
                        decoration: AppStyles.inputDecoration('Expense Name (പേര് / വിവരണം)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: AppStyles.inputDecoration('Amount (₹)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    label: const Text('ADD EXPENSE (ചെലവ് ചേർക്കുക)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: () async {
                      final name = descCtrl.text.trim();
                      final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                      if (name.isNotEmpty && amt > 0) {
                        final newItem = SiteExpenseItem(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          description: name,
                          amount: amt,
                          date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                        );
                        items.insert(0, newItem);
                        await saveExpenses(client.unitNumber, items);
                        descCtrl.clear();
                        amountCtrl.clear();
                        setSheetState(() {});
                        onUpdated();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Expanded(
                  child: items.isEmpty
                      ? const Center(child: Text('No expenses recorded for this site yet.'))
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, idx) {
                            final item = items[idx];
                            return ListTile(
                              dense: true,
                              title: Text(item.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              subtitle: Text(item.date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('₹${CalculatorUtils.formatIndianCurrency(item.amount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFDC2626), fontSize: 13)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                    onPressed: () async {
                                      items.removeAt(idx);
                                      await saveExpenses(client.unitNumber, items);
                                      setSheetState(() {});
                                      onUpdated();
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL EXPENSE (ആകെ ചെലവ്):', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF991B1B), fontSize: 12)),
                      Text('₹${CalculatorUtils.formatIndianCurrency(totalExpenses)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFDC2626), fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
