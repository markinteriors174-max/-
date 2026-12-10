import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/pdf_utils/wages_pdf_builder.dart';
import 'wages/wages_models.dart';
import 'wages/wages_storage_helper.dart';
import 'wages/wages_pin_helper.dart';
import 'wages/wages_edit_dialogs.dart';
import 'wages/wages_cooldown_helper.dart';

export 'wages/wages_models.dart';

class SiteWagesDialogHelper {
  static const List<String> defaultTeamWorkers = WagesStorageHelper.defaultTeamWorkers;

  static String getWeekdayMalayalam(DateTime d) {
    const daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const daysMl = ['തിങ്കൾ', 'ചൊവ്വ', 'ബുധൻ', 'വ്യാഴം', 'വെള്ളി', 'ശനി', 'ഞായർ'];
    int idx = d.weekday - 1;
    return '${daysEn[idx]} / ${daysMl[idx]}';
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

  static Future<double> loadAvailableCash(String unitNumber, String satKey) =>
      WagesStorageHelper.loadAvailableCash(unitNumber, satKey);

  static Future<void> saveAvailableCash(String unitNumber, String satKey, double amount) =>
      WagesStorageHelper.saveAvailableCash(unitNumber, satKey, amount);

  static Future<double> loadCarriedDebt(String unitNumber, String workerName) =>
      WagesStorageHelper.loadCarriedDebt(unitNumber, workerName);

  static Future<void> saveCarriedDebt(String unitNumber, String workerName, double amount) =>
      WagesStorageHelper.saveCarriedDebt(unitNumber, workerName, amount);

  static Future<List<RosterWorker>> loadRoster(String unitNumber) =>
      WagesStorageHelper.loadRoster(unitNumber);

  static Future<void> saveRoster(String unitNumber, List<RosterWorker> roster) =>
      WagesStorageHelper.saveRoster(unitNumber, roster);

  static Future<List<SiteWageEntry>> loadWages(String unitNumber) =>
      WagesStorageHelper.loadWages(unitNumber);

  static Future<void> saveWages(String unitNumber, List<SiteWageEntry> items) =>
      WagesStorageHelper.saveWages(unitNumber, items);

  static void showPdfPreviewDialog(
    BuildContext context,
    String title,
    Future<Uint8List> Function() pdfBytesFetcher,
  ) {
    showDialog(
      context: context,
      builder: (pCtx) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.90,
          height: MediaQuery.of(context).size.height * 0.80,
          child: Scaffold(
            appBar: AppBar(
              title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
            ),
            body: PdfPreview(
              build: (format) => pdfBytesFetcher(),
              allowPrinting: true,
              allowSharing: true,
              canChangePageFormat: false,
              canChangeOrientation: false,
            ),
          ),
        ),
      ),
    );
  }

  static void showWagesDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    final multiNamesCtrl = TextEditingController();
    final defaultRateCtrl = TextEditingController(text: '1000');

    DateTime selectedDate = DateTime.now();
    final bool isMonday = selectedDate.weekday == DateTime.monday;
    int selectedTab = 0; // 0: Daily Log, 1: Saturday Weekly Bill

    List<RosterWorker> roster = await loadRoster(client.unitNumber);
    List<SiteWageEntry> items = await loadWages(client.unitNumber);
    Map<String, String> greenStamps = await WagesStorageHelper.loadGreenTimestamps(client.unitNumber);

    final Map<String, TextEditingController> availCashCtrls = {};
    final Map<String, TextEditingController> workerRateCtrls = {};
    final Map<String, double> workerDebtMap = {};

    for (var w in roster) {
      final formattedRate = w.dailyRate % 1 == 0 ? w.dailyRate.toInt().toString() : w.dailyRate.toString();
      workerRateCtrls[w.id] = TextEditingController(text: formattedRate);
      loadCarriedDebt(client.unitNumber, w.name).then((val) {
        workerDebtMap[w.name] = val;
      });
    }

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final dateStr = DateFormat('dd-MM-yyyy').format(selectedDate);
          final double totalGrossWages = items.fold(0.0, (sum, i) => sum + i.grossWage);
          final double totalAdvances = items.fold(0.0, (sum, i) => sum + i.advanceAmount);
          final double totalNetPayable = items.fold(0.0, (sum, i) => sum + i.netPayable);

          final Map<String, List<SiteWageEntry>> saturdayGroups = {};
          for (var item in items) {
            final satKey = getSaturdayWeekKey(item.date);
            saturdayGroups.putIfAbsent(satKey, () => []).add(item);
            if (!availCashCtrls.containsKey(satKey)) {
              availCashCtrls[satKey] = TextEditingController();
              loadAvailableCash(client.unitNumber, satKey).then((val) {
                if (val > 0) {
                  availCashCtrls[satKey]?.text = val.toString();
                  setSheetState(() {});
                }
              });
            }
          }

          void editWorkerRate(RosterWorker w) async {
            await WagesEditDialogs.showEditRateDialog(
              context: ctx,
              worker: w,
              onSave: (newRate) async {
                final idx = roster.indexWhere((element) => element.id == w.id);
                if (idx != -1) {
                  roster[idx] = RosterWorker(id: w.id, name: w.name, dailyRate: newRate);
                  final updatedFormattedRate = newRate % 1 == 0 ? newRate.toInt().toString() : newRate.toString();
                  workerRateCtrls[w.id]?.text = updatedFormattedRate;
                  await saveRoster(client.unitNumber, roster);
                  setSheetState(() {});
                  onUpdated();
                }
              },
            );
          }

          void editWorkerAdvance(RosterWorker w) async {
            final workerEntries = items.where((e) => e.workerName == w.name).toList();
            final double currentAdv = workerEntries.fold(0.0, (s, e) => s + e.advanceAmount);

            await WagesEditDialogs.showEditAdvanceDialog(
              context: ctx,
              worker: w,
              currentAdv: currentAdv,
              onSave: (newAdv) async {
                final rate = double.tryParse(workerRateCtrls[w.id]?.text.trim() ?? '') ?? w.dailyRate;
                final existingIdx = items.indexWhere((e) => e.workerName == w.name && e.date == dateStr);

                if (existingIdx != -1) {
                  final existing = items[existingIdx];
                  items[existingIdx] = SiteWageEntry(
                    id: existing.id,
                    workerName: existing.workerName,
                    workerCount: existing.workerCount,
                    attendanceType: existing.attendanceType,
                    daysWorked: existing.daysWorked,
                    wagePerWorker: existing.wagePerWorker,
                    advanceAmount: newAdv,
                    overtimeExtra: existing.overtimeExtra,
                    date: existing.date,
                    dayName: existing.dayName,
                    note: existing.note,
                  );
                } else {
                  final newItem = SiteWageEntry(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    workerName: w.name,
                    workerCount: 1,
                    attendanceType: 'Full',
                    daysWorked: 0.0,
                    wagePerWorker: rate,
                    advanceAmount: newAdv,
                    overtimeExtra: 0.0,
                    date: dateStr,
                    dayName: getWeekdayMalayalam(selectedDate),
                    note: 'Advance Only',
                  );
                  items.add(newItem);
                }

                await saveWages(client.unitNumber, items);
                setSheetState(() {});
                onUpdated();
              },
            );
          }

          void handleGreenPress(RosterWorker w) async {
            final rate = double.tryParse(workerRateCtrls[w.id]?.text.trim() ?? '') ?? w.dailyRate;

            final allowed = WagesCooldownHelper.canPressGreen(
              context: ctx,
              worker: w,
              dateStr: dateStr,
              stampsMap: greenStamps,
            );

            if (!allowed) return;

            WagesCooldownHelper.recordGreenPress(
              workerId: w.id,
              dateStr: dateStr,
              stampsMap: greenStamps,
            );
            await WagesStorageHelper.saveGreenTimestamps(client.unitNumber, greenStamps);

            final existingIdx = items.indexWhere((e) => e.workerName == w.name && e.date == dateStr);
            double updatedDays = 1.0;

            if (existingIdx != -1) {
              final existing = items[existingIdx];
              updatedDays = existing.daysWorked + 1.0;
              items[existingIdx] = SiteWageEntry(
                id: existing.id,
                workerName: existing.workerName,
                workerCount: existing.workerCount,
                attendanceType: 'Full',
                daysWorked: updatedDays,
                wagePerWorker: rate,
                advanceAmount: existing.advanceAmount,
                overtimeExtra: existing.overtimeExtra,
                date: existing.date,
                dayName: existing.dayName,
                note: existing.note,
              );
            } else {
              final newItem = SiteWageEntry(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                workerName: w.name,
                workerCount: 1,
                attendanceType: 'Full',
                daysWorked: 1.0,
                wagePerWorker: rate,
                advanceAmount: 0.0,
                overtimeExtra: 0.0,
                date: dateStr,
                dayName: getWeekdayMalayalam(selectedDate),
                note: '',
              );
              items.add(newItem);
            }

            await saveWages(client.unitNumber, items);
            if (!ctx.mounted) return;
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text('✓ Recorded +1.0 Full Day for ${w.name}! Total: ${updatedDays.toStringAsFixed(1)} days (${updatedDays.toStringAsFixed(1)} പണി)'),
                backgroundColor: const Color(0xFF16A34A),
              ),
            );
            setSheetState(() {});
            onUpdated();
          }

          void handleYellowPress(RosterWorker w) async {
            final rate = double.tryParse(workerRateCtrls[w.id]?.text.trim() ?? '') ?? w.dailyRate;
            final existingIdx = items.indexWhere((e) => e.workerName == w.name && e.date == dateStr);

            if (existingIdx != -1) {
              final existing = items[existingIdx];
              items[existingIdx] = SiteWageEntry(
                id: existing.id,
                workerName: existing.workerName,
                workerCount: existing.workerCount,
                attendanceType: 'Half',
                daysWorked: 0.5,
                wagePerWorker: rate,
                advanceAmount: existing.advanceAmount,
                overtimeExtra: existing.overtimeExtra,
                date: existing.date,
                dayName: existing.dayName,
                note: existing.note,
              );
            } else {
              final newItem = SiteWageEntry(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                workerName: w.name,
                workerCount: 1,
                attendanceType: 'Half',
                daysWorked: 0.5,
                wagePerWorker: rate,
                advanceAmount: 0.0,
                overtimeExtra: 0.0,
                date: dateStr,
                dayName: getWeekdayMalayalam(selectedDate),
                note: '',
              );
              items.add(newItem);
            }

            await saveWages(client.unitNumber, items);
            if (!ctx.mounted) return;
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text('✓ Recorded 0.5 Half Day (അരപ്പണി) for ${w.name}!'),
                backgroundColor: const Color(0xFFD97706),
              ),
            );
            setSheetState(() {});
            onUpdated();
          }

          void handleRedPress(RosterWorker w) async {
            final rate = double.tryParse(workerRateCtrls[w.id]?.text.trim() ?? '') ?? w.dailyRate;
            final existingIdx = items.indexWhere((e) => e.workerName == w.name && e.date == dateStr);

            if (existingIdx != -1) {
              final existing = items[existingIdx];
              items[existingIdx] = SiteWageEntry(
                id: existing.id,
                workerName: existing.workerName,
                workerCount: existing.workerCount,
                attendanceType: 'Absent',
                daysWorked: 0.0,
                wagePerWorker: rate,
                advanceAmount: existing.advanceAmount,
                overtimeExtra: existing.overtimeExtra,
                date: existing.date,
                dayName: existing.dayName,
                note: existing.note,
              );
            } else {
              final newItem = SiteWageEntry(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                workerName: w.name,
                workerCount: 1,
                attendanceType: 'Absent',
                daysWorked: 0.0,
                wagePerWorker: rate,
                advanceAmount: 0.0,
                overtimeExtra: 0.0,
                date: dateStr,
                dayName: getWeekdayMalayalam(selectedDate),
                note: '',
              );
              items.add(newItem);
            }

            await saveWages(client.unitNumber, items);
            setSheetState(() {});
            onUpdated();
          }

          void loadFullTeamPreset() async {
            for (var name in defaultTeamWorkers) {
              if (!roster.any((w) => w.name == name)) {
                final newW = RosterWorker(
                  id: DateTime.now().millisecondsSinceEpoch.toString() + name,
                  name: name,
                  dailyRate: 1000.0,
                );
                roster.add(newW);
                workerRateCtrls[newW.id] = TextEditingController(text: '1000');
              }
            }
            await saveRoster(client.unitNumber, roster);
            setSheetState(() {});
          }

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.90,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.only(left: 16, right: 16, top: 14, bottom: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Internal contractor wages & roster tracking (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                        if (isMonday)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFF16A34A), borderRadius: BorderRadius.circular(4)),
                            child: const Text('🔄 MONDAY RENEWAL', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setSheetState(() => selectedTab = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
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
                              padding: const EdgeInsets.symmetric(vertical: 7),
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
                    const SizedBox(height: 8),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0F172A),
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                    ),
                                    icon: const Icon(Icons.flash_on, color: Colors.amber, size: 16),
                                    label: const Text('⚡ LOAD TEAM (രാജീവൻ, മാധു, ഗോകുൽ, ജിത്തു, ശിവാനന്ദ്)', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                    onPressed: loadFullTeamPreset,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              title: const Text('+ ADD OTHER WORKERS TO ROSTER', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                              subtitle: const Text('Add comma-separated names e.g. Suresh, Binu', style: TextStyle(fontSize: 9, color: Colors.black54)),
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: TextField(
                                        controller: multiNamesCtrl,
                                        decoration: AppStyles.inputDecoration('Worker Names'),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      flex: 1,
                                      child: TextField(
                                        controller: defaultRateCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: AppStyles.inputDecoration('Daily Rate ₹'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
                                    icon: const Icon(Icons.group_add, color: Colors.white, size: 16),
                                    label: const Text('ADD TO ROSTER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                                    onPressed: () async {
                                      final rawNames = multiNamesCtrl.text.trim();
                                      final defRate = double.tryParse(defaultRateCtrl.text.trim()) ?? 1000.0;
                                      if (rawNames.isNotEmpty) {
                                        final names = rawNames.split(RegExp(r'[\n,]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                                        for (var n in names) {
                                          if (!roster.any((w) => w.name.toUpperCase() == n.toUpperCase())) {
                                            final w = RosterWorker(
                                              id: DateTime.now().millisecondsSinceEpoch.toString() + n,
                                              name: n,
                                              dailyRate: defRate,
                                            );
                                            roster.add(w);
                                            workerRateCtrls[w.id] = TextEditingController(text: defRate % 1 == 0 ? defRate.toInt().toString() : defRate.toString());
                                          }
                                        }
                                        await saveRoster(client.unitNumber, roster);
                                        multiNamesCtrl.clear();
                                        setSheetState(() {});
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.calendar_today, size: 14, color: Colors.blue),
                                    label: Text('DATE: ${DateFormat('dd-MM-yyyy').format(selectedDate)} • ${getWeekdayMalayalam(selectedDate)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.black87)),
                                    onPressed: () async {
                                      final picked = await showDatePicker(
                                        context: ctx,
                                        initialDate: selectedDate,
                                        firstDate: DateTime(2020),
                                        lastDate: DateTime(2030),
                                      );
                                      if (picked != null) {
                                        setSheetState(() => selectedDate = picked);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            const Text('WORKER ROSTER (🟡 Adv PIN • 🟢 Net):', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: AppColors.labelColor)),
                            const SizedBox(height: 6),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: roster.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 6),
                              itemBuilder: (context, wIdx) {
                                final w = roster[wIdx];

                                final workerEntries = items.where((e) => e.workerName == w.name).toList();
                                final double wGross = workerEntries.fold(0.0, (s, e) => s + e.grossWage);
                                final double wAdv = workerEntries.fold(0.0, (s, e) => s + e.advanceAmount);
                                final double wNet = (wGross - wAdv) > 0 ? (wGross - wAdv) : 0.0;
                                final double carriedDebt = workerDebtMap[w.name] ?? 0.0;
                                final double totalPayableWithDebt = wNet + carriedDebt;

                                return Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.blue.shade200, width: 1.0),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(w.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Colors.black87)),
                                          Row(
                                            children: [
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                icon: const Icon(Icons.settings, color: Colors.black45, size: 16),
                                                tooltip: 'Edit Daily Wage Rate (Security PIN Required)',
                                                onPressed: () => editWorkerRate(w),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF1E40AF), size: 18),
                                                tooltip: 'PDF Preview Worker Statement',
                                                onPressed: () {
                                                  showPdfPreviewDialog(
                                                    ctx,
                                                    'PCM WAGE BILL - ${w.name}',
                                                    () => WagesPdfBuilder.generateWeeklyWagePdf(
                                                      client: client,
                                                      saturdayDate: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                                                      items: workerEntries.isNotEmpty ? workerEntries : items,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      if (carriedDebt > 0) ...[
                                        Text('• Carried Debt (മുൻപത്തെ കടം/ബാക്കി): ₹${CalculatorUtils.formatIndianCurrency(carriedDebt)}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.red)),
                                      ],
                                      const SizedBox(height: 4),

                                      Row(
                                        children: [
                                          // 1. Yellow Column: Advance ₹ Protected by Security PIN & Editable
                                          Expanded(
                                            child: InkWell(
                                              onTap: () => editWorkerAdvance(w),
                                              child: Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFFFFBEB),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: const Color(0xFFFCD34D)),
                                                ),
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.lock, size: 12, color: Color(0xFFB45309)),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          const Text('🟡 Adv ₹', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                                                          Text('₹${CalculatorUtils.formatIndianCurrency(wAdv)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                                                        ],
                                                      ),
                                                    ),
                                                    const Icon(Icons.edit, size: 12, color: Color(0xFFB45309)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),

                                          // 2. Green Column: Net / Final Amount After Deductions
                                          Expanded(
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFECFDF5),
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: const Color(0xFF6EE7B7)),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('🟢 Net / കിട്ടുന്നത്', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                                                  Text('₹${CalculatorUtils.formatIndianCurrency(totalPayableWithDebt)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF059669))),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),

                                      // 3 Circular Attendance Action Buttons
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          InkWell(
                                            onTap: () => handleGreenPress(w),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF16A34A),
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                              child: const Text('🟢 FULL (+1.0)', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          InkWell(
                                            onTap: () => handleYellowPress(w),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFD97706),
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                              child: const Text('🟡 HALF (0.5)', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          InkWell(
                                            onTap: () => handleRedPress(w),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFDC2626),
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                              child: const Text('🔴 LEAVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 10),
                            const Divider(height: 1),
                            const SizedBox(height: 6),

                            selectedTab == 0
                                ? (items.isEmpty
                                    ? const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No wage entries recorded for this site yet. Tap 🟢 🟡 🔴 above.', style: TextStyle(fontSize: 11, color: Colors.grey))))
                                    : ListView.separated(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: items.length,
                                        separatorBuilder: (_, __) => const Divider(height: 1),
                                        itemBuilder: (context, idx) {
                                          final item = items[idx];
                                          final isGreen = item.attendanceType == 'Full';
                                          final isYellow = item.attendanceType == 'Half';

                                          return ListTile(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            title: Row(
                                              children: [
                                                Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: isGreen ? Colors.green : (isYellow ? Colors.amber.shade800 : Colors.red),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    '${item.workerName} • ${item.date} (${item.dayName.isNotEmpty ? item.dayName : "N/A"})',
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            subtitle: Text('Status: ${item.attendanceDisplayLabel} • Rate: ₹${CalculatorUtils.formatIndianCurrency(item.wagePerWorker)} ${item.advanceAmount > 0 ? "• Adv: ₹${CalculatorUtils.formatIndianCurrency(item.advanceAmount)}" : ""} ${item.note.isNotEmpty ? "• ${item.note}" : ""}', style: const TextStyle(fontSize: 9, color: Colors.black54)),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    Text('Net: ₹${CalculatorUtils.formatIndianCurrency(item.netPayable)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 12)),
                                                    if (item.advanceAmount > 0) Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(item.grossWage)}', style: const TextStyle(fontSize: 8.5, color: Colors.grey)),
                                                  ],
                                                ),
                                                IconButton(
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                                  onPressed: () async {
                                                    final pinVerified = await WagesPinHelper.promptPin1234(
                                                      ctx,
                                                      title: 'DELETE WAGE ENTRY',
                                                      subtitle: 'Enter Security PIN to confirm deletion of entry for ${item.workerName}',
                                                    );
                                                    if (pinVerified) {
                                                      items.removeAt(idx);
                                                      await saveWages(client.unitNumber, items);
                                                      setSheetState(() {});
                                                      onUpdated();
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ))
                                : (saturdayGroups.isEmpty
                                    ? const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No weekly bill history available.', style: TextStyle(fontSize: 11, color: Colors.grey))))
                                    : ListView.separated(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: saturdayGroups.keys.length,
                                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                                        itemBuilder: (context, sIdx) {
                                          final satKey = saturdayGroups.keys.elementAt(sIdx);
                                          final groupItems = saturdayGroups[satKey]!;
                                          final double weekGross = groupItems.fold(0.0, (sum, g) => sum + g.grossWage);
                                          final double weekAdv = groupItems.fold(0.0, (sum, g) => sum + g.advanceAmount);
                                          final double weekNet = groupItems.fold(0.0, (sum, g) => sum + g.netPayable);

                                          final availCtrl = availCashCtrls[satKey] ?? TextEditingController();
                                          final double availCash = double.tryParse(availCtrl.text.trim()) ?? 0.0;
                                          final double remainingCash = availCash > 0 ? (availCash - weekNet) : 0.0;

                                          return Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFFBEB),
                                              borderRadius: BorderRadius.circular(8),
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
                                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10),
                                                      ),
                                                    ),
                                                    Text(
                                                      'Paid: ₹${CalculatorUtils.formatIndianCurrency(weekNet)}',
                                                      style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 13.5),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                TextField(
                                                  controller: availCtrl,
                                                  keyboardType: TextInputType.number,
                                                  decoration: AppStyles.inputDecoration('Available Wage Cash / Budget ₹ (കയ്യിലുള്ള തുക)'),
                                                  onSubmitted: (val) async {
                                                    final pinVerified = await WagesPinHelper.promptPin1234(
                                                      ctx,
                                                      title: 'UPDATE AVAILABLE CASH',
                                                      subtitle: 'Enter Security PIN to save budget amount ₹$val',
                                                    );
                                                    if (pinVerified) {
                                                      final amt = double.tryParse(val.trim()) ?? 0.0;
                                                      await saveAvailableCash(client.unitNumber, satKey, amt);
                                                      setSheetState(() {});
                                                    }
                                                  },
                                                ),
                                                if (availCash > 0) ...[
                                                  const SizedBox(height: 6),
                                                  Container(
                                                    padding: const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFECFDF5),
                                                      borderRadius: BorderRadius.circular(6),
                                                      border: Border.all(color: const Color(0xFF6EE7B7)),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            const Text('• Available Cash (കയ്യിലുള്ള തുക):', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                                                            Text('₹${CalculatorUtils.formatIndianCurrency(availCash)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF047857))),
                                                          ],
                                                        ),
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            const Text('• Amount Paid (കൊടുത്ത തുക):', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                                            Text('₹${CalculatorUtils.formatIndianCurrency(weekNet)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
                                                          ],
                                                        ),
                                                        const Divider(height: 8),
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            const Text('• Remaining Cash (ബാക്കി കൈയിലുള്ള തുക):', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFFB45309))),
                                                            Text('₹${CalculatorUtils.formatIndianCurrency(remainingCash)}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: remainingCash >= 0 ? const Color(0xFF059669) : Colors.red)),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                                const SizedBox(height: 6),
                                                ...groupItems.map((g) {
                                                  return Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Expanded(
                                                              child: Text(
                                                                '• ${g.workerName} (${g.attendanceDisplayLabel} @ ₹${CalculatorUtils.formatIndianCurrency(g.wagePerWorker)})',
                                                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
                                                              ),
                                                            ),
                                                            Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(g.grossWage)}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.black87)),
                                                          ],
                                                        ),
                                                        if (g.advanceAmount > 0)
                                                          Padding(
                                                            padding: const EdgeInsets.only(left: 10),
                                                            child: Row(
                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                              children: [
                                                                Text('   Adv: -₹${CalculatorUtils.formatIndianCurrency(g.advanceAmount)}', style: const TextStyle(fontSize: 9, color: Colors.red)),
                                                                Text('   Net: ₹${CalculatorUtils.formatIndianCurrency(g.netPayable)}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                                              ],
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  );
                                                }),
                                                const Divider(height: 10),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        const Text('WEEKLY NET PAYABLE (ബാക്കി തുക):', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: Color(0xFFB45309))),
                                                        if (weekAdv > 0) Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(weekGross)} | Adv: -₹${CalculatorUtils.formatIndianCurrency(weekAdv)}', style: const TextStyle(fontSize: 8.5, color: Colors.black54)),
                                                      ],
                                                    ),
                                                    Text('₹${CalculatorUtils.formatIndianCurrency(weekNet)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF15803D))),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: OutlinedButton.icon(
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: const Color(0xFFB45309),
                                                      side: const BorderSide(color: Color(0xFFD97706)),
                                                    ),
                                                    icon: const Icon(Icons.picture_as_pdf, size: 15),
                                                    label: const Text('PREVIEW SATURDAY BILL PDF', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                                    onPressed: () {
                                                      showPdfPreviewDialog(
                                                        ctx,
                                                        'SATURDAY WEEKLY BILL - $satKey',
                                                        () => WagesPdfBuilder.generateWeeklyWagePdf(
                                                          client: client,
                                                          saturdayDate: satKey,
                                                          items: groupItems,
                                                          availableCash: availCash,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      )),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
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
                              const Text('TOTAL WAGES (ആകെ കൂലി):', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1E40AF), fontSize: 10.5)),
                              if (totalAdvances > 0) Text('Gross: ₹${CalculatorUtils.formatIndianCurrency(totalGrossWages)} | Adv: -₹${CalculatorUtils.formatIndianCurrency(totalAdvances)}', style: const TextStyle(fontSize: 8.5, color: Colors.black54)),
                            ],
                          ),
                          Text('₹${CalculatorUtils.formatIndianCurrency(totalNetPayable)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 14.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
