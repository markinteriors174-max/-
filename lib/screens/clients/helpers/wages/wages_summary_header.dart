import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';

class WagesSummaryHeader extends StatelessWidget {
  final double totalGrossWages;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const WagesSummaryHeader({
    super.key,
    required this.totalGrossWages,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.payments_rounded, color: Color(0xFF38BDF8), size: 18),
                  SizedBox(width: 6),
                  Text('TOTAL WAGES (ആകെ കൂലി)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                ],
              ),
              Text('₹ ${CalculatorUtils.formatIndianCurrency(totalGrossWages)}', style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w900, fontSize: 14)),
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
                      color: selectedTab == 0 ? const Color(0xFF2563EB) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('DAILY LOG', style: TextStyle(color: selectedTab == 0 ? Colors.white : const Color(0xFF94A3B8), fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => onTabChanged(1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: selectedTab == 1 ? const Color(0xFF2563EB) : Colors.transparent,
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
