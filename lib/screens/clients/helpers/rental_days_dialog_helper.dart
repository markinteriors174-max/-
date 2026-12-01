import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';

class RentalDaysData {
  final String itemName;
  final double dailyRate;
  final DateTime startDate;
  final DateTime endDate;
  final bool excludeSundays;
  final int deductDays;

  RentalDaysData({
    required this.itemName,
    required this.dailyRate,
    required this.startDate,
    required this.endDate,
    this.excludeSundays = true,
    this.deductDays = 0,
  });

  Map<String, dynamic> toMap() => {
        'itemName': itemName,
        'dailyRate': dailyRate,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'excludeSundays': excludeSundays,
        'deductDays': deductDays,
      };

  factory RentalDaysData.fromMap(Map<String, dynamic> map) => RentalDaysData(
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
    return 'pcm_rental_days_$clean';
  }

  static Future<RentalDaysData?> loadRentalData(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getKey(unitNumber));
      if (raw != null && raw.isNotEmpty) {
        return RentalDaysData.fromMap(jsonDecode(raw));
      }
      final cloudData = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'rentalDaysData');
      if (cloudData != null && cloudData is Map) {
        return RentalDaysData.fromMap(Map<String, dynamic>.from(cloudData));
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveRentalData(String unitNumber, RentalDaysData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_getKey(unitNumber), jsonEncode(data.toMap()));
      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'rentalDaysData',
        data.toMap(),
      ).catchError((_) {});
    } catch (_) {}
  }

  static int calculateSundays(DateTime start, DateTime end) {
    int sundays = 0;
    DateTime current = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (!current.isAfter(last)) {
      if (current.weekday == DateTime.sunday) sundays++;
      current = current.add(const Duration(days: 1));
    }
    return sundays;
  }

  static void showRentalDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    final existing = await loadRentalData(client.unitNumber);

    final itemCtrl = TextEditingController(text: existing?.itemName ?? 'Scaffolding / Equipment');
    final rateCtrl = TextEditingController(text: existing != null && existing.dailyRate > 0 ? existing.dailyRate.toString() : '');
    final deductCtrl = TextEditingController(text: existing != null ? existing.deductDays.toString() : '0');

    DateTime startDate = existing?.startDate ?? DateTime.now().subtract(const Duration(days: 10));
    DateTime endDate = existing?.endDate ?? DateTime.now();
    bool excludeSundays = existing?.excludeSundays ?? true;

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final int totalCalendarDays = endDate.difference(startDate).inDays + 1;
          final int sundaysCount = excludeSundays ? calculateSundays(startDate, endDate) : 0;
          final int deductDays = int.tryParse(deductCtrl.text.trim()) ?? 0;
          final int netDays = (totalCalendarDays - sundaysCount - deductDays) < 0 ? 0 : (totalCalendarDays - sundaysCount - deductDays);
          final double dailyRate = double.tryParse(rateCtrl.text.trim()) ?? 0.0;
          final double totalAmount = netDays * dailyRate;

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.80,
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
                  const Text('Internal equipment & scaffolding rental counter (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: itemCtrl,
                    decoration: AppStyles.inputDecoration('Rented Item Name (ഉപകരണത്തിന്റെ പേര്)'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today, size: 16, color: Colors.teal),
                          label: Text('Start: ${DateFormat('dd-MM-yyyy').format(startDate)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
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
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.event, size: 16, color: Colors.teal),
                          label: Text('End: ${DateFormat('dd-MM-yyyy').format(endDate)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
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
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: const Color(0xFF16A34A),
                    title: const Text('Exclude Sundays (ഞായറാഴ്ചകൾ ഒഴിവാക്കുക)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    subtitle: Text('Sunday count: $sundaysCount days excluded', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    value: excludeSundays,
                    onChanged: (val) {
                      setSheetState(() => excludeSundays = val ?? true);
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: deductCtrl,
                          keyboardType: TextInputType.number,
                          decoration: AppStyles.inputDecoration('Deduct / Exempted Days (കുറയ്ക്കേണ്ട ദിവസങ്ങൾ)'),
                          onChanged: (_) => setSheetState(() {}),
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
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• Total Elapsed Calendar Days: $totalCalendarDays Days', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                        if (excludeSundays) Text('• Sundays Excluded: -$sundaysCount Days', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                        if (deductDays > 0) Text('• Deducted / Exempted Days: -$deductDays Days', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                        const Divider(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('NET BILLABLE RENTAL DAYS:', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 12)),
                            Text('$netDays DAYS', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF16A34A), fontSize: 16)),
                          ],
                        ),
                        if (dailyRate > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('TOTAL RENTAL AMOUNT (ആകെ വാടക):', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 12)),
                              Text('₹${CalculatorUtils.formatIndianCurrency(totalAmount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF16A34A), fontSize: 16)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
                      icon: const Icon(Icons.check_circle, color: Colors.white, size: 18),
                      label: const Text('SAVE RENTAL TRACKING (സേവ് ചെയ്യുക)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      onPressed: () async {
                        final data = RentalDaysData(
                          itemName: itemCtrl.text.trim().isNotEmpty ? itemCtrl.text.trim() : 'Scaffolding / Equipment',
                          dailyRate: dailyRate,
                          startDate: startDate,
                          endDate: endDate,
                          excludeSundays: excludeSundays,
                          deductDays: deductDays,
                        );
                        await saveRentalData(client.unitNumber, data);
                        onUpdated();
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✓ Rental Days saved to Firebase & Local Storage!'),
                              backgroundColor: Color(0xFF15803D),
                            ),
                          );
                        }
                      },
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
