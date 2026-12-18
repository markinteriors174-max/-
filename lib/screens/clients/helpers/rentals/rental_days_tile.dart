import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../services/upi_payment_launcher.dart';
import '../../../../utils/calculator_utils.dart';
import 'rental_days_entry.dart';

class RentalDaysTile extends StatelessWidget {
  final RentalDaysEntry item;
  final VoidCallback onDelete;

  const RentalDaysTile({
    super.key,
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
                const SizedBox(height: 2),
                Text('${DateFormat('dd/MM/yy').format(item.startDate)} → ${DateFormat('dd/MM/yy').format(item.endDate)} • ${item.netDays} Net Days${item.phoneNumber.isNotEmpty ? " • 📞 ${item.phoneNumber}" : ""}', style: const TextStyle(fontSize: 9.5, color: Colors.black54)),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('₹${CalculatorUtils.formatIndianCurrency(item.netAmount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF16A34A), fontSize: 12.5)),
              const SizedBox(width: 4),
              if (item.phoneNumber.isNotEmpty)
                InkWell(
                  onTap: () => UpiPaymentLauncher.makePhoneCall(context, item.phoneNumber),
                  child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFBFDBFE))), child: const Icon(Icons.call, size: 12, color: Color(0xFF1D4ED8))),
                ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => UpiPaymentLauncher.launchGPay(context: context, name: item.itemName, phone: item.phoneNumber, upiId: item.upiId, amount: item.netAmount),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(6)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.payment, size: 10, color: Colors.white), SizedBox(width: 2), Text('GPay', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900))])),
              ),
              IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red), onPressed: onDelete, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            ],
          ),
        ],
      ),
    );
  }
}
