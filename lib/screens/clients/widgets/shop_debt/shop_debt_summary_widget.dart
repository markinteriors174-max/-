import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';

class ShopDebtSummaryWidget extends StatelessWidget {
  final double totalShops;
  final double vehicleCharge;
  final double paid;
  final double clientBalance;

  const ShopDebtSummaryWidget({
    super.key,
    required this.totalShops,
    required this.vehicleCharge,
    required this.paid,
    required this.clientBalance,
  });

  @override
  Widget build(BuildContext context) {
    final combinedTotal = (totalShops + vehicleCharge) - paid;
    final remaining = combinedTotal > 0 ? combinedTotal : 0.0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('4. സമ്മറി & ബാക്കി തുക (Summary Breakdown)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF166534))),
          const SizedBox(height: 4),
          _row('കടം ആകെ (Total Shop Debt):', totalShops, const Color(0xFF15803D)),
          _row('വണ്ടി കൂലി (Vehicle Charge):', vehicleCharge, const Color(0xFF2563EB)),
          _row('കൊടുത്തത് (Paid Amount):', paid, const Color(0xFF16A34A)),
          const Divider(height: 8, color: Color(0xFF86EFAC)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('ഇനി കൊടുക്കാനുള്ളത് (Net Total):', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF166534))),
              Text('₹${CalculatorUtils.formatIndianCurrency(remaining)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double val, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
          Text('₹${CalculatorUtils.formatIndianCurrency(val)}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}
