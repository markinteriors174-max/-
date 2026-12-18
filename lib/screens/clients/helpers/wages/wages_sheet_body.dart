import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/client_model.dart';
import '../../../../theme/app_theme.dart';
import 'wages_date_header.dart';
import 'wages_models.dart';
import 'wages_saturday_bill_tab.dart';
import 'wages_summary_card.dart';
import 'wages_worker_card.dart';

class WagesSheetBody extends StatelessWidget {
  final Client client;
  final DateTime selectedDate;
  final int selectedTab;
  final List<RosterWorker> roster;
  final List<SiteWageEntry> items;
  final Map<String, TextEditingController> wageCtrls;
  final Map<String, TextEditingController> advCtrls;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<int> onTabChanged;
  final void Function(RosterWorker w, double wage, double adv) onUpdateEntry;
  final void Function(int index) onDeleteWorker;

  const WagesSheetBody({
    super.key,
    required this.client,
    required this.selectedDate,
    required this.selectedTab,
    required this.roster,
    required this.items,
    required this.wageCtrls,
    required this.advCtrls,
    required this.onDateChanged,
    required this.onTabChanged,
    required this.onUpdateEntry,
    required this.onDeleteWorker,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd-MM-yyyy').format(selectedDate);
    final double totalEarned = items.fold(0.0, (s, i) => s + i.grossWage);
    final double totalPaid = items.fold(0.0, (s, i) => s + i.advanceAmount);

    final dayEntries = items.where((e) => e.date == dateStr && (e.grossWage > 0 || e.advanceAmount > 0)).toList();
    final int activeWorkerCount = dayEntries.length;
    final double dayTotalWage = dayEntries.fold(0.0, (s, i) => s + i.grossWage);

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('SITE WAGES: ${client.unitNumber}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.border)),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 8),
            WagesDateHeader(
              selectedDate: selectedDate,
              onDateChanged: onDateChanged,
              activeWorkerCount: activeWorkerCount,
              dayTotalWage: dayTotalWage,
            ),
            const SizedBox(height: 10),
            WagesSummaryCard(
              totalEarned: totalEarned,
              totalPaid: totalPaid,
              selectedTab: selectedTab,
              onTabChanged: onTabChanged,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: selectedTab == 0
                  ? ListView.builder(
                      itemCount: roster.length,
                      itemBuilder: (context, i) {
                        final w = roster[i];
                        final entry = items.firstWhere((e) => (e.workerName == w.name || e.id == w.id) && e.date == dateStr, orElse: () => SiteWageEntry(id: '', workerName: w.name, workerCount: 1, wagePerWorker: 0, date: dateStr));
                        return WagesWorkerCard(
                          worker: w,
                          entry: entry,
                          wageController: wageCtrls[w.id] ?? TextEditingController(),
                          advController: advCtrls[w.id] ?? TextEditingController(),
                          onChanged: (wage, adv) => onUpdateEntry(w, wage, adv),
                          onDelete: () => onDeleteWorker(i),
                        );
                      },
                    )
                  : WagesSaturdayBillTab(items: items),
            ),
          ],
        ),
      ),
    );
  }
}
