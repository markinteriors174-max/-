import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';

class RentalDaysEntry {
  final String id;
  final String itemName;
  final double dailyRate;
  final DateTime startDate;
  final DateTime endDate;
  final bool excludeSundays;
  final int deductDays;

  RentalDaysEntry({
    required this.id,
    required this.itemName,
    required this.dailyRate,
    required this.startDate,
    required this.endDate,
    this.excludeSundays = true,
    this.deductDays = 0,
  });

  int get totalCalendarDays => endDate.difference(startDate).inDays + 1;

  int get sundaysCount {
    if (!excludeSundays) return 0;
    int sundays = 0;
    DateTime current = DateTime(startDate.year, startDate.month, startDate.day);
    final last = DateTime(endDate.year, endDate.month, endDate.day);
    while (!current.isAfter(last)) {
      if (current.weekday == DateTime.sunday) sundays++;
      current = current.add(const Duration(days: 1));
    }
    return sundays;
  }

  int get netDays {
    final calc = totalCalendarDays - sundaysCount - deductDays;
    return calc < 0 ? 0 : calc;
  }

  double get netAmount => netDays * dailyRate;

  Map<String, dynamic> toMap() => {
        'id': id,
        'itemName': itemName,
        'dailyRate': dailyRate,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'excludeSundays': excludeSundays,
        'deductDays': deductDays,
      };

  factory RentalDaysEntry.fromMap(Map<String, dynamic> map) => RentalDaysEntry(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        itemName: map['itemName'] ?? 'Scaffolding / Equipment',
        dailyRate: (map['dailyRate'] as num?)?.toDouble() ?? 0.0,
        startDate: DateTime.tryParse(map['startDate'] ?? '') ?? DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.tryParse(map['endDate'] ?? '') ?? DateTime.now(),
        excludeSundays: map['excludeSundays'] as bool? ?? true,
        deductDays: (map['deductDays'] as num?)?.toInt() ?? 0,
      );
}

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
      final cloudData = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'rentalDaysEntries');
      if (cloudData != null && cloudData is List) {
        return cloudData.map((e) => RentalDaysEntry.fromMap(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveRentalEntries(String unitNumber, List<RentalDaysEntry> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((i) => i.toMap()).toList());
      await prefs.setString(_getKey(unitNumber), raw);
      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'rentalDaysEntries',
        items.map((i) => i.toMap()).toList(),
      ).catchError((_) {});
    } catch (_) {}
  }

  static void showRentalDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    List<RentalDaysEntry> entries = await loadRentalEntries(client.unitNumber);

    final itemCtrl = TextEditingController(text: 'Scaffolding / Equipment');
    final rateCtrl = TextEditingController();
    final deductCtrl = TextEditingController(text: '0');

    DateTime startDate = DateTime.now().subtract(const Duration(days: 10));
    DateTime endDate = DateTime.now();
    bool excludeSundays = true;

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final int totalCalendarDays = endDate.difference(startDate).inDays + 1;
          final int sundaysCount = excludeSundays ? RentalDaysEntry(id: '', itemName: '', dailyRate: 0, startDate: startDate, endDate: endDate, excludeSundays: excludeSundays).sundaysCount : 0;
          final int deductDays = int.tryParse(deductCtrl.text.trim()) ?? 0;
          final int currentNetDays = (totalCalendarDays - sundaysCount - deductDays) < 0 ? 0 : (totalCalendarDays - sundaysCount - deductDays);
          final double currentRate = double.tryParse(rateCtrl.text.trim()) ?? 0.0;
          final double currentItemTotal = currentNetDays * currentRate;

          final double combinedTotalAmount = entries.fold(0.0, (sum, e) => sum + e.netAmount);
          final int combinedNetDays = entries.fold(0, (sum, e) => sum + e.netDays);

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.85,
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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.date_range, color: Color(0xFF16A34A), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'RENTAL DAYS TRACKER (വാടക ദിവസം)',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: AppColors.labelColor),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Text('Internal contractor equipment rental tracking (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                  const SizedBox(height: 12),

                  // Form Container to Add Rental Item
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF86EFAC), width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ADD / EDIT RENTED ITEM (ഉപകരണം ചേർക്കുക):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
                        const SizedBox(height: 8),
                        TextField(
                          controller: itemCtrl,
                          decoration: AppStyles.inputDecoration('Rented Item Name (ഉപകരണത്തിന്റെ പേര്)'),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.calendar_today, size: 15, color: Colors.teal),
                                label: Text('Start: ${DateFormat('dd-MM-yyyy').format(startDate)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.black87)),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: ctx,
                                    initialDate: startDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (picked != null) {
                                    setSheetState(() => startDate = picked);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.event, size: 15, color: Colors.teal),
                                label: Text('End: ${DateFormat('dd-MM-yyyy').format(endDate)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.black87)),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: ctx,
                                    initialDate: endDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (picked != null) {
                                    setSheetState(() => endDate = picked);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeColor: const Color(0xFF16A34A),
                          title: const Text('Exclude Sundays (ഞായറാഴ്ചകൾ ഒഴിവാക്കുക)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          subtitle: Text('Sunday count: $sundaysCount days excluded', style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
                          value: excludeSundays,
                          onChanged: (val) {
                            setSheetState(() => excludeSundays = val ?? true);
                          },
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue.shade600, width: 1.5),
                                ),
                                child: TextField(
                                  controller: deductCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'DEDUCT / EXEMPTED DAYS (കുറയ്ക്കേണ്ട ദിവസങ്ങൾ)',
                                    labelStyle: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.blue),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (_) => setSheetState(() {}),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: rateCtrl,
                                keyboardType: TextInputType.number,
                                decoration: AppStyles.inputDecoration('Daily Rate ₹ (ദിവസ വാടക)'),
                                onChanged: (_) => setSheetState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('• Net Billable Days: $currentNetDays Days ($totalCalendarDays Total - $sundaysCount Sunday - $deductDays Deducted) | Item Total: ₹${CalculatorUtils.formatIndianCurrency(currentItemTotal)}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
                            icon: const Icon(Icons.add_circle, color: Colors.white, size: 18),
                            label: const Text('+ ADD RENTAL ITEM (ഉപകരണം ചേർക്കുക)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5)),
                            onPressed: () async {
                              final name = itemCtrl.text.trim();
                              if (name.isNotEmpty) {
                                final entry = RentalDaysEntry(
                                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                                  itemName: name,
                                  dailyRate: currentRate,
                                  startDate: startDate,
                                  endDate: endDate,
                                  excludeSundays: excludeSundays,
                                  deductDays: deductDays,
                                );
                                entries.insert(0, entry);
                                await saveRentalEntries(client.unitNumber, entries);
                                itemCtrl.text = 'Scaffolding / Equipment';
                                rateCtrl.clear();
                                deductCtrl.text = '0';
                                setSheetState(() {});
                                onUpdated();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Text('ADDED RENTAL ITEMS (${entries.length}):', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.labelColor)),
                  const SizedBox(height: 6),

                  // List of Rented Items
                  entries.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(child: Text('No rental items added yet.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, idx) {
                            final item = entries[idx];
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
                                        const SizedBox(height: 2),
                                        Text('${DateFormat('dd/MM/yy').format(item.startDate)} → ${DateFormat('dd/MM/yy').format(item.endDate)} • ${item.netDays} Net Days (${item.sundaysCount} Sun, ${item.deductDays} Deducted)', style: const TextStyle(fontSize: 9.5, color: Colors.black54)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('₹${CalculatorUtils.formatIndianCurrency(item.netAmount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF16A34A), fontSize: 13)),
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                        onPressed: () async {
                                          entries.removeAt(idx);
                                          await saveRentalEntries(client.unitNumber, entries);
                                          setSheetState(() {});
                                          onUpdated();
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF4ADE80)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('COMBINED TOTAL RENTAL:', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 11)),
                            Text('$combinedNetDays Net Billable Days Across ${entries.length} Items', style: const TextStyle(fontSize: 9.5, color: Colors.black87)),
                          ],
                        ),
                        Text('₹${CalculatorUtils.formatIndianCurrency(combinedTotalAmount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF16A34A), fontSize: 17)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
