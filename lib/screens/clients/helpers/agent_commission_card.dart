import 'package:flutter/material.dart';
import '../../../services/upi_payment_launcher.dart';
import '../../../utils/calculator_utils.dart';
import 'site_internal_share_service.dart';

class AgentCommissionCard extends StatelessWidget {
  final SiteAgentCommission item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onTogglePaid;

  const AgentCommissionCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onTogglePaid,
  });

  @override
  Widget build(BuildContext context) {
    final hasLoc = item.location.trim().isNotEmpty;
    final hasPhone = item.phone.trim().isNotEmpty;
    final subInfo = [if (hasLoc) item.location.trim(), if (hasPhone) item.phone.trim()].join(' • ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(item.agentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87))),
                if (hasPhone) ...[
                  InkWell(
                    onTap: () => UpiPaymentLauncher.makePhoneCall(context, item.phone),
                    child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFBFDBFE))), child: const Icon(Icons.call, size: 12, color: Color(0xFF1D4ED8))),
                  ),
                  const SizedBox(width: 4),
                ],
                InkWell(
                  onTap: () => UpiPaymentLauncher.launchGPay(context: context, name: item.agentName, phone: item.phone, amount: item.amount),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(6)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.payment, size: 10, color: Colors.white), SizedBox(width: 2), Text('GPay', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900))])),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () => onTogglePaid(!item.isPaid),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: item.isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFFEDD5), borderRadius: BorderRadius.circular(12), border: Border.all(color: item.isPaid ? const Color(0xFF16A34A) : const Color(0xFFEA580C))),
                    child: Text(item.isPaid ? '✓ Paid' : 'Due', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: item.isPaid ? const Color(0xFF166534) : const Color(0xFFC2410C))),
                  ),
                ),
                IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF4F46E5)), onPressed: onEdit, constraints: const BoxConstraints(), padding: const EdgeInsets.symmetric(horizontal: 2)),
                IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent), onPressed: onDelete, constraints: const BoxConstraints(), padding: const EdgeInsets.symmetric(horizontal: 2)),
              ],
            ),
            if (subInfo.isNotEmpty) ...[const SizedBox(height: 2), Text(subInfo, style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700))],
            const SizedBox(height: 4),
            Text('${item.percentage.toStringAsFixed(1)}%  •  ₹${CalculatorUtils.formatIndianCurrency(item.amount)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF312E81))),
          ],
        ),
      ),
    );
  }
}
