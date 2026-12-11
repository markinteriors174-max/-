import 'package:flutter/material.dart';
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
                Expanded(
                  child: Text(
                    item.agentName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                  ),
                ),
                InkWell(
                  onTap: () => onTogglePaid(!item.isPaid),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFFEDD5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: item.isPaid ? const Color(0xFF16A34A) : const Color(0xFFEA580C)),
                    ),
                    child: Text(
                      item.isPaid ? 'കൊടുത്തു ✓' : 'കൊടുക്കാനുണ്ട്',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: item.isPaid ? const Color(0xFF166534) : const Color(0xFFC2410C),
                      ),
                    ),
                  ),
                ),
                IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF4F46E5)), onPressed: onEdit, constraints: const BoxConstraints(), padding: const EdgeInsets.symmetric(horizontal: 4)),
                IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent), onPressed: onDelete, constraints: const BoxConstraints(), padding: const EdgeInsets.symmetric(horizontal: 4)),
              ],
            ),
            if (subInfo.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(subInfo, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
            ],
            const SizedBox(height: 4),
            Text(
              '${item.percentage.toStringAsFixed(1)}%  •  ₹${CalculatorUtils.formatIndianCurrency(item.amount)}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF312E81)),
            ),
          ],
        ),
      ),
    );
  }
}
