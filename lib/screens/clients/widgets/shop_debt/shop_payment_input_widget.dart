import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/calculator_utils.dart';
import '../../helpers/shop_debt_item.dart';

class ShopPaymentInputWidget extends StatelessWidget {
  final TextEditingController amtCtrl;
  final TextEditingController dateCtrl;
  final List<ShopPaymentItem> payments;
  final VoidCallback onAddPayment;
  final ValueChanged<int> onDeletePayment;

  const ShopPaymentInputWidget({
    super.key,
    required this.amtCtrl,
    required this.dateCtrl,
    required this.payments,
    required this.onAddPayment,
    required this.onDeletePayment,
  });

  @override
  Widget build(BuildContext context) {
    final totalPaid = payments.fold(0.0, (s, p) => s + p.amount);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFCE8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFEF08A), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('3. കൊടുത്തത് / Amount Paid', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF854D0E))),
              Text('Total Paid: ₹${CalculatorUtils.formatIndianCurrency(totalPaid)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFFCA8A04))),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: AppStyles.inputDecoration('കൊടുത്തത് ₹'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: dateCtrl,
                  decoration: AppStyles.inputDecoration('തീയതി (Date)'),
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFCA8A04),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: onAddPayment,
                child: const Text('+ PAY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if (payments.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(maxHeight: 90),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: payments.length,
                itemBuilder: (ctx, idx) {
                  final p = payments[idx];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 3),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Paid: ₹${CalculatorUtils.formatIndianCurrency(p.amount)} (${p.date})', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF854D0E))),
                        GestureDetector(
                          onTap: () => onDeletePayment(idx),
                          child: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
