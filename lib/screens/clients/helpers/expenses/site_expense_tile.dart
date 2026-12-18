import 'package:flutter/material.dart';
import '../../../../services/upi_payment_launcher.dart';
import '../../../../utils/calculator_utils.dart';
import 'site_expense_item.dart';

class SiteExpenseTile extends StatelessWidget {
  final SiteExpenseItem item;
  final VoidCallback onDelete;

  const SiteExpenseTile({
    super.key,
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      title: Text(item.description, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: Color(0xFF0F172A))),
      subtitle: Text('${item.date}${item.phoneNumber.isNotEmpty ? " • 📞 ${item.phoneNumber}" : ""}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('₹${CalculatorUtils.formatIndianCurrency(item.amount)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFDC2626), fontSize: 12.5)),
          const SizedBox(width: 4),
          if (item.phoneNumber.isNotEmpty)
            InkWell(
              onTap: () => UpiPaymentLauncher.makePhoneCall(context, item.phoneNumber),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFBFDBFE))),
                child: const Icon(Icons.call, size: 12, color: Color(0xFF1D4ED8)),
              ),
            ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => UpiPaymentLauncher.launchGPay(context: context, name: item.description, phone: item.phoneNumber, upiId: item.upiId, amount: item.amount),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(6)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.payment, size: 10, color: Colors.white),
                  SizedBox(width: 2),
                  Text('GPay', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red), onPressed: onDelete),
        ],
      ),
    );
  }
}
