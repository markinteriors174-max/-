import 'package:flutter/material.dart';
import '../../../../services/site_button_voice_guide.dart';
import '../../../../utils/calculator_utils.dart';

class SitePaymentReceivedSummaryBox extends StatelessWidget {
  final double lastPaidAmount;
  final double totalPaid;
  final double balanceDue;
  final VoidCallback onOpenPaymentLog;

  const SitePaymentReceivedSummaryBox({
    super.key,
    required this.lastPaidAmount,
    required this.totalPaid,
    required this.balanceDue,
    required this.onOpenPaymentLog,
  });

  @override
  Widget build(BuildContext context) {
    final int lastInt = lastPaidAmount.round();
    final int balInt = balanceDue.round();
    final String voiceText = lastPaidAmount > 0
        ? '$lastInt രൂപ അയച്ചിട്ടുണ്ട്. ഇനി $balInt രൂപ ബാക്കിയുണ്ട്.'
        : 'ഇതുവരെ പൈസ കിട്ടിയിട്ടില്ല. ആകെ $balInt രൂപ ബാക്കിയുണ്ട്.';

    final bool hasBalance = balanceDue > 0;
    final Color balColor = hasBalance ? const Color(0xFFDC2626) : const Color(0xFF16A34A);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF0F766E), width: 1.6),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: const Color(0xFF0F766E), borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 14),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'GPay / Payment Received',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF0F766E)),
                  ),
                ],
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      SiteButtonVoiceGuide.instance.speak(context, 'Payment Summary', voiceText);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF0F766E), width: 1.2),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                      ),
                      child: const Icon(Icons.volume_up_rounded, size: 14, color: Color(0xFFD97706)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: onOpenPaymentLog,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F766E),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('PAYMENT LOG', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Last: ₹${lastPaidAmount > 0 ? CalculatorUtils.formatIndianCurrency(lastPaidAmount) : "0"}',
                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
              ),
              Text(
                'Total Paid: ₹${CalculatorUtils.formatIndianCurrency(totalPaid)}',
                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
              ),
              Text(
                'Bal: ₹${CalculatorUtils.formatIndianCurrency(balanceDue)}',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: balColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
