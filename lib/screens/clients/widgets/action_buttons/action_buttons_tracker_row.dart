import 'package:flutter/material.dart';
import 'action_button_item.dart';

class ActionButtonsTrackerRow extends StatelessWidget {
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenSheetQuality;
  final VoidCallback onOpenQrHistory;
  final VoidCallback onOpenExpenses;
  final VoidCallback onOpenRentalDays;
  final VoidCallback onOpenWages;
  final VoidCallback onOpenProfit;
  final VoidCallback? onOpenAgentCommission;
  final VoidCallback? onOpenWorkerShare;
  final bool? agentCommissionPaid;
  final bool? workerSharePaid;
  final VoidCallback? onToggleFinished;
  final bool isFinished;

  const ActionButtonsTrackerRow({
    super.key,
    required this.onOpenAttendance,
    required this.onOpenSheetQuality,
    required this.onOpenQrHistory,
    required this.onOpenExpenses,
    required this.onOpenRentalDays,
    required this.onOpenWages,
    required this.onOpenProfit,
    this.onOpenAgentCommission,
    this.onOpenWorkerShare,
    this.agentCommissionPaid,
    this.workerSharePaid,
    this.onToggleFinished,
    this.isFinished = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ActionButtonItem(icon: Icons.engineering, label: 'ATTENDANCE', onTap: onOpenAttendance, bgColor: Colors.purple.shade700, textColor: Colors.white),
        ActionButtonItem(icon: Icons.layers_outlined, label: 'SHEET QUALITY', onTap: onOpenSheetQuality, bgColor: const Color(0xFFC084FC), textColor: Colors.white),
        ActionButtonItem(icon: Icons.qr_code_2, label: 'QR HISTORY', onTap: onOpenQrHistory, bgColor: const Color(0xFFD97706), textColor: Colors.white),
        ActionButtonItem(icon: Icons.receipt_long, label: 'EXPENSES', onTap: onOpenExpenses, bgColor: const Color(0xFFDC2626), textColor: Colors.white),
        ActionButtonItem(icon: Icons.date_range, label: 'RENTAL DAYS', onTap: onOpenRentalDays, bgColor: const Color(0xFF16A34A), textColor: Colors.white),
        ActionButtonItem(icon: Icons.payments, label: 'WAGES', onTap: onOpenWages, bgColor: const Color(0xFF2563EB), textColor: Colors.white),
        ActionButtonItem(icon: Icons.insights, label: 'PROFIT', onTap: onOpenProfit, bgColor: const Color(0xFFD97706), textColor: Colors.white),
        if (onOpenAgentCommission != null)
          ActionButtonItem(
            icon: agentCommissionPaid == true ? Icons.check_circle : Icons.handshake_outlined,
            label: agentCommissionPaid == null ? 'AGENT COMMISSION' : (agentCommissionPaid! ? 'AGENT COMMISSION ✓' : 'AGENT COMMISSION • DUE'),
            onTap: onOpenAgentCommission!,
            bgColor: const Color(0xFF4F46E5),
            textColor: Colors.white,
          ),
        if (onOpenWorkerShare != null)
          ActionButtonItem(
            icon: workerSharePaid == true ? Icons.verified : Icons.business_center_outlined,
            label: workerSharePaid == null ? 'WORKER SITE SHARE' : (workerSharePaid! ? 'WORKER SHARE ✓' : 'WORKER SHARE • DUE'),
            onTap: onOpenWorkerShare!,
            bgColor: const Color(0xFF0F766E),
            textColor: Colors.white,
          ),
        if (onToggleFinished != null)
          ActionButtonItem(
            icon: isFinished ? Icons.folder_open : Icons.check_circle_outline,
            label: isFinished ? 'SITE FOLDER' : 'FINISHING',
            onTap: onToggleFinished!,
            bgColor: isFinished ? const Color(0xFF4338CA) : const Color(0xFF0F766E),
            textColor: Colors.white,
          ),
      ],
    );
  }
}
