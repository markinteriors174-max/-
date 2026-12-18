import 'package:flutter/material.dart';
import '../models/pending_payment_match.dart';
import '../services/customer_sync_service.dart';
import '../services/database_service.dart';
import '../services/payment_auto_matcher_service.dart';
import '../utils/calculator_utils.dart';
import '../models/quotation.dart';
import 'pending_payment_client_picker.dart';

class PendingPaymentConfirmationBanner extends StatelessWidget {
  const PendingPaymentConfirmationBanner({super.key});

  void _addPaymentToClient(BuildContext context, PendingPaymentMatch match, String unitNumber) async {
    try {
      final q = await DatabaseService.instance.getQuotationByProjectIdOrUnit(unitNumber);
      if (q != null) {
        final newRecord = PaymentRecord(
          description: 'Payment Received via UPI (${match.senderName.isNotEmpty ? match.senderName : "Bank Credit"})',
          amount: match.amount,
          date: DateTime.now().toString().split('.').first,
        );
        final updatedPayments = [...q.payments, newRecord];
        final updatedQ = q.copyWith(
          payments: updatedPayments,
          paidAmount: q.paidAmount + match.amount,
          balanceAmount: (q.totalAmount - (q.paidAmount + match.amount)).clamp(0.0, double.infinity),
        );
        await DatabaseService.instance.updateQuotation(updatedQ);
        try { await CustomerSyncService.instance.saveQuotationToCloud(updatedQ); } catch (_) {}
      }
      await PaymentAutoMatcherService.instance.resolveMatch(match.id, newStatus: 'added');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✓ ₹${CalculatorUtils.formatIndianCurrency(match.amount)} added to $unitNumber Payment History!'), backgroundColor: const Color(0xFF15803D)),
        );
      }
    } catch (e) {
      debugPrint('Error adding matched payment: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<PendingPaymentMatch>>(
      valueListenable: PaymentAutoMatcherService.instance.pendingMatchesNotifier,
      builder: (context, pendingList, child) {
        if (pendingList.isEmpty) return const SizedBox.shrink();

        final match = pendingList.first;
        final int totalPending = pendingList.length;
        final bool isNamed = match.matchedClientUnit != null;
        final String sourceLabel = match.bankSource ?? 'Bank Credit';
        final String displayText = isNamed
            ? '₹${CalculatorUtils.formatIndianCurrency(match.amount)} received from ${match.senderName} — Add to ${match.matchedClientName}?'
            : '₹${CalculatorUtils.formatIndianCurrency(match.amount)} received ($sourceLabel) — Assign to a client?';

        return Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF59E0B), width: 1.8), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [const Icon(Icons.notifications_active, color: Color(0xFFF59E0B), size: 18), const SizedBox(width: 6), Text('INCOMING PAYMENT DETECTED ${totalPending > 1 ? "($totalPending Pending)" : ""}', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w900, fontSize: 10.5, letterSpacing: 0.5))]),
                  Text('₹${CalculatorUtils.formatIndianCurrency(match.amount)}', style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w900, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 6),
              Text(displayText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), padding: const EdgeInsets.symmetric(vertical: 8)),
                      icon: Icon(isNamed ? Icons.check_circle : Icons.person_search_rounded, size: 14, color: Colors.white),
                      label: Text(isNamed ? 'YES (ADD)' : 'PICK CLIENT', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        if (isNamed) {
                          _addPaymentToClient(context, match, match.matchedClientUnit!);
                        } else {
                          PendingPaymentClientPicker.show(context, amount: match.amount, onClientSelected: (uNum) {
                            _addPaymentToClient(context, match, uNum);
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF38BDF8), side: const BorderSide(color: Color(0xFF38BDF8)), padding: const EdgeInsets.symmetric(vertical: 8)),
                      onPressed: () async {
                        await PaymentAutoMatcherService.instance.resolveMatch(match.id, newStatus: 'ignored');
                      },
                      child: const Text('NO (IGNORE)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
