import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../utils/calculator_utils.dart';

class WagesDateHeader extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final int activeWorkerCount;
  final double dayTotalWage;

  const WagesDateHeader({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    required this.activeWorkerCount,
    required this.dayTotalWage,
  });

  static String getWeekdayMalayalam(DateTime d) {
    const daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const daysMl = ['തിങ്കൾ', 'ചൊവ്വ', 'ബുധൻ', 'വ്യാഴം', 'വെള്ളി', 'ശനി', 'ഞായർ'];
    int idx = d.weekday - 1;
    return '${daysEn[idx]} / ${daysMl[idx]}';
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd-MM-yyyy').format(selectedDate);
    final weekdayStr = getWeekdayMalayalam(selectedDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 18),
                onPressed: () => onDateChanged(selectedDate.subtract(const Duration(days: 1))),
                tooltip: 'Previous Day',
              ),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) onDateChanged(picked);
                },
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, color: Color(0xFFF59E0B), size: 20),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateStr,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                        ),
                        Text(
                          '($weekdayStr)',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.bold, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                onPressed: () => onDateChanged(selectedDate.add(const Duration(days: 1))),
                tooltip: 'Next Day',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$activeWorkerCount Workers  •  ₹${CalculatorUtils.formatIndianCurrency(dayTotalWage)} Today',
              style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w900, fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }
}
