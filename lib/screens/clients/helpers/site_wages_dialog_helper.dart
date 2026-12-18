import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/client_model.dart';
import 'wages/wages_models.dart';
import 'wages/wages_sheet_body.dart';
import 'wages/wages_storage_helper.dart';

export 'wages/wages_models.dart';

class SiteWagesDialogHelper {
  static Future<List<SiteWageEntry>> loadWages(String unitNumber) => WagesStorageHelper.loadWages(unitNumber);
  static Future<void> saveWages(String unitNumber, List<SiteWageEntry> items) => WagesStorageHelper.saveWages(unitNumber, items);

  static void showWagesDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    DateTime selectedDate = DateTime.now();
    int selectedTab = 0;

    List<RosterWorker> roster = await WagesStorageHelper.loadRoster(client.unitNumber);
    List<SiteWageEntry> items = await WagesStorageHelper.loadWages(client.unitNumber);

    final Map<String, TextEditingController> wageCtrls = {};
    final Map<String, TextEditingController> advCtrls = {};

    void syncControllersForDate(DateTime d) {
      final dStr = DateFormat('dd-MM-yyyy').format(d);
      for (var w in roster) {
        final entry = items.firstWhere((e) => (e.workerName == w.name || e.id == w.id) && e.date == dStr, orElse: () => SiteWageEntry(id: '', workerName: w.name, workerCount: 1, wagePerWorker: 0, date: dStr));
        wageCtrls[w.id] = TextEditingController(text: entry.wagePerWorker > 0 ? (entry.wagePerWorker % 1 == 0 ? entry.wagePerWorker.toInt().toString() : entry.wagePerWorker.toString()) : '');
        advCtrls[w.id] = TextEditingController(text: entry.advanceAmount > 0 ? (entry.advanceAmount % 1 == 0 ? entry.advanceAmount.toInt().toString() : entry.advanceAmount.toString()) : '');
      }
    }

    syncControllersForDate(selectedDate);
    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final dateStr = DateFormat('dd-MM-yyyy').format(selectedDate);
          return WagesSheetBody(
            client: client,
            selectedDate: selectedDate,
            selectedTab: selectedTab,
            roster: roster,
            items: items,
            wageCtrls: wageCtrls,
            advCtrls: advCtrls,
            onDateChanged: (newDate) {
              selectedDate = newDate;
              syncControllersForDate(selectedDate);
              setSheetState(() {});
            },
            onTabChanged: (tab) => setSheetState(() => selectedTab = tab),
            onUpdateEntry: (w, wage, adv) {
              final idx = items.indexWhere((e) => (e.workerName == w.name || e.id == w.id) && e.date == dateStr);
              if (wage > 0 || adv > 0) {
                final newEntry = SiteWageEntry(
                  id: '${w.id}_$dateStr', workerName: w.name, workerCount: 1, daysWorked: 1.0,
                  wagePerWorker: wage, advanceAmount: adv, date: dateStr, dayName: DateFormat('EEEE').format(selectedDate),
                );
                if (idx != -1) { items[idx] = newEntry; } else { items.add(newEntry); }
              } else if (idx != -1) {
                items.removeAt(idx);
              }
              WagesStorageHelper.saveWages(client.unitNumber, items);
              onUpdated();
              setSheetState(() {});
            },
            onDeleteWorker: (i) {
              roster.removeAt(i);
              WagesStorageHelper.saveRoster(client.unitNumber, roster);
              setSheetState(() {});
            },
          );
        },
      ),
    );
  }
}
