import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';
import '../../../services/pdf_utils/wages_pdf_builder.dart';

class SiteWageEntry {
  final String id;
  final String workerName;
  final int workerCount;
  final double daysWorked;
  final double wagePerWorker;
  final double advanceAmount;
  final String date;
  final String note;

  SiteWageEntry({
    required this.id,
    required this.workerName,
    required this.workerCount,
    this.daysWorked = 1.0,
    required this.wagePerWorker,
    this.advanceAmount = 0.0,
    required this.date,
    this.note = '',
  });

  double get grossWage => workerCount * daysWorked * wagePerWorker;
  double get totalWage => grossWage;
  double get netPayable => (grossWage - advanceAmount) > 0 ? (grossWage - advanceAmount) : 0.0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'workerName': workerName,
        'workerCount': workerCount,
        'daysWorked': daysWorked,
        'wagePerWorker': wagePerWorker,
        'advanceAmount': advanceAmount,
        'date': date,
        'note': note,
      };

  factory SiteWageEntry.fromMap(Map<String, dynamic> map) => SiteWageEntry(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        workerName: map['workerName'] ?? 'Worker / Team',
        workerCount: (map['workerCount'] as num?)?.toInt() ?? 1,
        daysWorked: (map['daysWorked'] as num?)?.toDouble() ?? 1.0,
        wagePerWorker: (map['wagePerWorker'] as num?)?.toDouble() ?? 0.0,
        advanceAmount: (map['advanceAmount'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
        note: map['note'] ?? '',
      );
}

class SiteWagesDialogHelper {
  static String _getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_wages_$clean';
  }

  static String getSaturdayWeekKey(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final d = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        int daysUntilSaturday = (DateTime.saturday - d.weekday + 7) % 7;
        final sat = d.add(Duration(days: daysUntilSaturday));
        return DateFormat('dd-MM-yyyy').format(sat);
      }
    } catch (_) {}
    return 'Current Week';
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

      // Archive each wage entry to dedicated persistent collection 'site_wages_archive'
      for (var item in items) {
        CustomerSyncService.instance.archiveWageEntryToCloud(unitNumber, item.toMap()).catchError((_) {});
      }
    } catch (_) {}
  }

  static void showWagesDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    final nameCtrl = TextEditingController(text: 'Anil / Worker');
    final workerCtrl = TextEditingController(text: '1');
    final daysCtrl = TextEditingController(text: '1');
    final wageCtrl = TextEditingController();
    final advanceCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    int selectedTab = 0; // 0: Daily Log, 1: Saturday Weekly Bill
    List<SiteWageEntry> items = await loadWages(client.unitNumber);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final double totalGrossWages = items.fold(0.0, (sum, i) => sum + i.grossWage);
          final double totalAdvances = items.fold(0.0, (sum, i) => sum + i.advanceAmount);
          final double totalNetPayable = items.fold(0.0, (sum, i) => sum + i.netPayable);

          // Group entries by Saturday Week Ending
          final Map<String, List<SiteWageEntry>> saturdayGroups = {};
          for (var item in items) {
            final satKey = getSaturdayWeekKey(item.date);
            saturdayGroups.putIfAbsent(satKey, () => []).add(item);
          }

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.88,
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
                const Text('Internal contractor wages & advance tracker (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                const SizedBox(height: 10),

                // View Toggle: Daily Log vs Saturday Weekly Bill
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setSheetState(() => selectedTab = 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selectedTab == 0 ? const Color(0xFF2563EB) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text('DAILY LOG (ദിവസ കൂലി)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: selectedTab == 0 ? Colors.white : Colors.black87)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => setSheetState(() => selectedTab = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selectedTab == 1 ? const Color(0xFFD97706) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text('SATURDAY BILL (ശനി ബില്ല്)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: selectedTab == 1 ? Colors.white : Colors.black87)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Input Form
                TextField(
                  controller: nameCtrl,
                  decoration: AppStyles.inputDecoration('Worker Name (വർക്കറുടെ പേര് / ടീം)'),
                ),
                const SizedBox(height: 8),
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
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: daysCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: AppStyles.inputDecoration('Days (ദിവസം)'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: wageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: AppStyles.inputDecoration('Daily Rate ₹'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: advanceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: AppStyles.inputDecoration('Advance ₹ (അഡ്വാൻസ്)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: noteCtrl,
                        decoration: AppStyles.inputDecoration('Note (പണി വിവരണം)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
                    icon: const Icon(Icons.add_circle, color: Colors.white, size: 18),
                    label: const Text('ADD WAGE ENTRY (കൂലി ചേർക്കുക)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5)),
                    onPressed: () async {
                      final wName = nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : 'Worker / Team';
                      final count = int.tryParse(workerCtrl.text.trim()) ?? 1;
                      final days = double.tryParse(daysCtrl.text.trim()) ?? 1.0;
                      final wage = double.tryParse(wageCtrl.text.trim()) ?? 0.0;
                      final adv = double.tryParse(advanceCtrl.text.trim()) ?? 0.0;
                      final note = noteCtrl.text.trim();
                      if (count > 0 && wage > 0) {
                        final newItem = SiteWageEntry(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          workerName: wName,
                          workerCount: count,
                          daysWorked: days,
                          wagePerWorker: wage,
                          advanceAmount: adv,
                          date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                          note: note,
                        );
                        items.insert(0, newItem);
                        await saveWages(client.unitNumber, items);
                        wageCtrl.clear();
                        advanceCtrl.clear();
                        noteCtrl.clear();
                        setSheetState(() {});
                        onUpdated();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 6),

                // Main Content List Area
                Expanded(
                  child: selectedTab == 0
                      // 0. Daily Log List
                      ? (items.isEmpty
                          ? const Center(child: Text('No wage entries recorded for this site yet.', style: TextStyle(fontSize: 11, color: Colors.grey)))
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, idx) {
                                final item = items[idx];
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text('${item.workerName} • ${item.workerCount} Workers × ${item.daysWorked} Days @ ₹${CalculatorUtils.formatIndianCurrency(item.wagePerWorker)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                                  subtitle: Text('${item.date} ${item.advanceAmount > 0 ? "• Adv: ₹${CalculatorUtils.formatIndianCurrency(item.advanceAmount)}" : ""} ${item.note.isNotEmpty ? "• ${item.note}" : ""}', style: const TextStyle(fontSize: 9.5, color: Colors.black54)),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text('Net: ₹${CalculatorUtils.formatIndianCurrency(item.netPayable)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 12.5)),
                                          if (item.advanceAmount > 0) Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(item.grossWage)}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                        ],
                                      ),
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
                            ))
                      // 1. Saturday Evening Weekly Bill Summary
                      : (saturdayGroups.isEmpty
                          ? const Center(child: Text('No weekly bill history available.', style: TextStyle(fontSize: 11, color: Colors.grey)))
                          : ListView.separated(
                              itemCount: saturdayGroups.keys.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, sIdx) {
                                final satKey = saturdayGroups.keys.elementAt(sIdx);
                                final groupItems = saturdayGroups[satKey]!;
                                final double weekGross = groupItems.fold(0.0, (sum, g) => sum + g.grossWage);
                                final double weekAdv = groupItems.fold(0.0, (sum, g) => sum + g.advanceAmount);
                                final double weekNet = groupItems.fold(0.0, (sum, g) => sum + g.netPayable);

                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFBEB),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFFCD34D), width: 1.2),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFD97706),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'SATURDAY BILL • $satKey',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10.5),
                                            ),
                                          ),
                                          Text(
                                            'Net: ₹${CalculatorUtils.formatIndianCurrency(weekNet)}',
                                            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 14),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      ...groupItems.map((g) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 3),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '• ${g.workerName} (${g.workerCount} Wk, ${g.daysWorked} Dys)',
                                                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.black87),
                                                    ),
                                                  ),
                                                  Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(g.grossWage)}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                                                ],
                                              ),
                                              if (g.advanceAmount > 0)
                                                Padding(
                                                  padding: const EdgeInsets.only(left: 10),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text('   Adv: -₹${CalculatorUtils.formatIndianCurrency(g.advanceAmount)}', style: const TextStyle(fontSize: 9.5, color: Colors.red)),
                                                      Text('   Net: ₹${CalculatorUtils.formatIndianCurrency(g.netPayable)}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );
                                      }),
                                      const Divider(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text('WEEKLY NET PAYABLE (ബാക്കി തുക):', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10.5, color: Color(0xFFB45309))),
                                              if (weekAdv > 0) Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(weekGross)} | Adv: -₹${CalculatorUtils.formatIndianCurrency(weekAdv)}', style: const TextStyle(fontSize: 9, color: Colors.black54)),
                                            ],
                                          ),
                                          Text('₹${CalculatorUtils.formatIndianCurrency(weekNet)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF15803D))),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: const Color(0xFFB45309),
                                            side: const BorderSide(color: Color(0xFFD97706)),
                                          ),
                                          icon: const Icon(Icons.picture_as_pdf, size: 16),
                                          label: const Text('PRINT SATURDAY BILL PDF', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                                          onPressed: () async {
                                            final pdfBytes = await WagesPdfBuilder.generateWeeklyWagePdf(
                                              client: client,
                                              saturdayDate: satKey,
                                              items: groupItems,
                                            );
                                            await Printing.layoutPdf(
                                              onLayout: (format) async => pdfBytes,
                                              name: 'PCM_Weekly_Wage_Bill_${client.unitNumber}_$satKey.pdf',
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            )),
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TOTAL WAGES (ആകെ കൂലി):', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1E40AF), fontSize: 11)),
                          if (totalAdvances > 0) Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(totalGrossWages)} | Adv: -₹${CalculatorUtils.formatIndianCurrency(totalAdvances)}', style: const TextStyle(fontSize: 9, color: Colors.black54)),
                        ],
                      ),
                      Text('₹${CalculatorUtils.formatIndianCurrency(totalNetPayable)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 15)),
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
