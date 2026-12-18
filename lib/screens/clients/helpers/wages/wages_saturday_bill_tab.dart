import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';
import 'wages_models.dart';

class WagesSaturdayBillTab extends StatelessWidget {
  final List<SiteWageEntry> items;

  const WagesSaturdayBillTab({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, List<SiteWageEntry>> dateGroups = {};
    for (var item in items) {
      if (item.grossWage > 0 || item.advanceAmount > 0) {
        dateGroups.putIfAbsent(item.date, () => []).add(item);
      }
    }

    final sortedDates = dateGroups.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    if (sortedDates.isEmpty) {
      return const Center(
        child: Text(
          'No wage entries recorded for this site yet.',
          style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 12),
        ),
      );
    }

    return ListView.builder(
      itemCount: sortedDates.length,
      itemBuilder: (context, idx) {
        final dStr = sortedDates[idx];
        final group = dateGroups[dStr]!;
        final int workerCount = group.length;
        final double dayWage = group.fold(0.0, (s, e) => s + e.grossWage);
        final double dayPaid = group.fold(0.0, (s, e) => s + e.advanceAmount);
        final double dayBalance = (dayWage - dayPaid).clamp(0, double.infinity);

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.event_available_rounded, size: 16, color: Color(0xFF2563EB)),
                      const SizedBox(width: 6),
                      Text(dStr, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF0F172A))),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                        child: Text('$workerCount Workers', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                      ),
                    ],
                  ),
                  Text('Day Total: ₹${CalculatorUtils.formatIndianCurrency(dayWage)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF0F172A))),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Paid: ₹${CalculatorUtils.formatIndianCurrency(dayPaid)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                  Text('Balance: ₹${CalculatorUtils.formatIndianCurrency(dayBalance)}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: dayBalance > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A))),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
