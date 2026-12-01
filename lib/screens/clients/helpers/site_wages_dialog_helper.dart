import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';

class SiteWageEntry {
  final String id;
  final int workerCount;
  final double wagePerWorker;
  final String date;
  final String note;

  SiteWageEntry({
    required this.id,
    required this.workerCount,
    required this.wagePerWorker,
    required this.date,
    this.note = '',
  });

  double get totalWage => workerCount * wagePerWorker;

  Map<String, dynamic> toMap() => {
        'id': id,
        'workerCount': workerCount,
        'wagePerWorker': wagePerWorker,
        'date': date,
        'note': note,
      };

  factory SiteWageEntry.fromMap(Map<String, dynamic> map) => SiteWageEntry(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        workerCount: (map['workerCount'] as num?)?.toInt() ?? 1,
        wagePerWorker: (map['wagePerWorker'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
        note: map['note'] ?? '',
      );
}

class SiteWagesDialogHelper {
  static String _getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_wages_$clean';
  }

  static Future<List<SiteWageEntry>> loadWages(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_getKey(unitNumber));
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => SiteWageEntry.fromMap(Map<String, dynamic>.from(e))).toList();
      }
      final cloudData = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'siteWageEntries');
      if (cloudData != null && cloudData is List) {
        return cloudData.map((e) => SiteWageEntry.fromMap(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveWages(String unitNumber, List<SiteWageEntry> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(items.map((i) => i.toMap()).toList());
      await prefs.setString(_getKey(unitNumber), raw);
      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'siteWageEntries',
        items.map((i) => i.toMap()).toList(),
      ).catchError((_) {});
    } catch (_) {}
  }

  static void showWagesDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    final workerCtrl = TextEditingController(text: '1');
    final wageCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    List<SiteWageEntry> items = await loadWages(client.unitNumber);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final double totalWages = items.fold(0.0, (sum, i) => sum + i.totalWage);

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.82,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.payments, color: Color(0xFF2563EB), size: 22),
                        SizedBox(width: 8),
                        Text(
                          'SITE WAGES TRACKER (കൂലി കണക്ക്)',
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
                const Text('Internal contractor wages tracker (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: workerCtrl,
                        keyboardType: TextInputType.number,
                        decoration: AppStyles.inputDecoration('Workers (ആൾ)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: wageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: AppStyles.inputDecoration('Wage / Person ₹ (കൂലി)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  decoration: AppStyles.inputDecoration('Work Note (പണി വിവരണം)'),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
                    icon: const Icon(Icons.add_circle, color: Colors.white, size: 18),
                    label: const Text('ADD WAGE ENTRY (കൂലി ചേർക്കുക)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: () async {
                      final count = int.tryParse(workerCtrl.text.trim()) ?? 1;
                      final wage = double.tryParse(wageCtrl.text.trim()) ?? 0.0;
                      final note = noteCtrl.text.trim();
                      if (count > 0 && wage > 0) {
                        final newItem = SiteWageEntry(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          workerCount: count,
                          wagePerWorker: wage,
                          date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                          note: note,
                        );
                        items.insert(0, newItem);
                        await saveWages(client.unitNumber, items);
                        workerCtrl.text = '1';
                        wageCtrl.clear();
                        noteCtrl.clear();
                        setSheetState(() {});
                        onUpdated();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 4),
                Expanded(
                  child: items.isEmpty
                      ? const Center(child: Text('No wages recorded for this site yet.', style: TextStyle(fontSize: 11, color: Colors.grey)))
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, idx) {
                            final item = items[idx];
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text('${item.workerCount} Workers × ₹${CalculatorUtils.formatIndianCurrency(item.wagePerWorker)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              subtitle: Text('${item.date} ${item.note.isNotEmpty ? "• ${item.note}" : ""}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('₹${CalculatorUtils.formatIndianCurrency(item.totalWage)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 13)),
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                    onPressed: () async {
                                      items.removeAt(idx);
                                      await saveWages(client.unitNumber, items);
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
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL WAGES (കൂലി ടോട്ടൽ):', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1E40AF), fontSize: 11.5)),
                      Text('₹${CalculatorUtils.formatIndianCurrency(totalWages)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 15)),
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
