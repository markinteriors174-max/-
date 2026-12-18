import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';

class WagesSummaryCard extends StatelessWidget {
  final double totalEarned;
  final double totalPaid;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const WagesSummaryCard({
    super.key,
    required this.totalEarned,
    required this.totalPaid,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final double balanceDue = (totalEarned - totalPaid).clamp(0, double.infinity);
    final Color balanceColor = balanceDue > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const Text('Total Earned / ആകെ', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('₹${CalculatorUtils.formatIndianCurrency(totalEarned)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11.5)),
                  ],
                ),
              ),
              Container(width: 1, height: 24, color: const Color(0xFF334155)),
              Expanded(
                child: Column(
                  children: [
                    const Text('Total Paid / കൊടുത്തത്', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('₹${CalculatorUtils.formatIndianCurrency(totalPaid)}', style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w900, fontSize: 11.5)),
                  ],
                ),
              ),
              Container(width: 1, height: 24, color: const Color(0xFF334155)),
              Expanded(
                child: Column(
                  children: [
                    const Text('Balance Due / ബാക്കി', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('₹${CalculatorUtils.formatIndianCurrency(balanceDue)}', style: TextStyle(color: balanceColor, fontWeight: FontWeight.w900, fontSize: 11.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => onTabChanged(0),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: selectedTab == 0 ? const Color(0xFF2563EB) : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('DAILY LOG', style: TextStyle(color: selectedTab == 0 ? Colors.white : const Color(0xFF94A3B8), fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: () => onTabChanged(1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: selectedTab == 1 ? const Color(0xFF2563EB) : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('SATURDAY BILL', style: TextStyle(color: selectedTab == 1 ? Colors.white : const Color(0xFF94A3B8), fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
