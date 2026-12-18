import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'action_buttons/workspace_section_1_work.dart';
import 'action_buttons/workspace_section_2_money.dart';
import 'action_buttons/workspace_section_3_operations.dart';
import 'action_buttons/workspace_section_4_closing.dart';

class ActionButtonsBar extends StatelessWidget {
  final bool hasPin, isPinning, isFinished;
  final double lastPaidAmount, totalPaid, balanceDue;
  final VoidCallback onPinLocation, onOpenCalculator, onLiveUpdate, onOpenChat, onVoipCall;
  final VoidCallback onOpenAttendance, onOpenSheetQuality, onOpenQrHistory, onOpenExpenses, onOpenRentalDays, onOpenWages, onOpenProfit;
  final VoidCallback? onOpenAgentCommission, onOpenWorkerShare, onToggleFinished, onDelete;
  final bool? agentCommissionPaid, workerSharePaid;
  final VoidCallback? onOpenMaterials, onOpenSitePhotos, onOpenExtraWork, onOpenWhatsApp, onOpenHandoverPdf;
  final int materialsCount, photosCount;
  final double extraWorkTotal;

  const ActionButtonsBar({
    super.key,
    required this.hasPin, required this.isPinning, required this.onPinLocation, required this.onOpenCalculator,
    this.lastPaidAmount = 0.0, this.totalPaid = 0.0, this.balanceDue = 0.0,
    required this.onLiveUpdate, required this.onOpenChat, required this.onVoipCall, required this.onOpenAttendance,
    required this.onOpenSheetQuality, required this.onOpenQrHistory, required this.onOpenExpenses, required this.onOpenRentalDays,
    required this.onOpenWages, required this.onOpenProfit, this.onOpenAgentCommission, this.onOpenWorkerShare,
    this.agentCommissionPaid, this.workerSharePaid, this.onToggleFinished, this.isFinished = false, this.onDelete,
    this.onOpenMaterials, this.materialsCount = 0, this.onOpenSitePhotos, this.photosCount = 0,
    this.onOpenExtraWork, this.extraWorkTotal = 0.0, this.onOpenWhatsApp, this.onOpenHandoverPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WorkspaceSection1Work(
                onOpenCalculator: onOpenCalculator,
                onOpenExtraWork: onOpenExtraWork,
                extraWorkTotal: extraWorkTotal,
                onOpenSheetQuality: onOpenSheetQuality,
                onOpenQrHistory: onOpenQrHistory,
              ),
              const SizedBox(height: 12),
              WorkspaceSection2Money(
                lastPaidAmount: lastPaidAmount,
                totalPaid: totalPaid,
                balanceDue: balanceDue,
                onOpenPaymentLog: onOpenQrHistory,
                onOpenExpenses: onOpenExpenses,
                onOpenWages: onOpenWages,
                onOpenRentalDays: onOpenRentalDays,
                onOpenAgentCommission: onOpenAgentCommission,
                onOpenWorkerShare: onOpenWorkerShare,
                agentCommissionPaid: agentCommissionPaid,
                workerSharePaid: workerSharePaid,
                onOpenProfit: onOpenProfit,
              ),
              const SizedBox(height: 12),
              WorkspaceSection3Operations(
                hasPin: hasPin,
                isPinning: isPinning,
                onPinLocation: onPinLocation,
                onOpenMaterials: onOpenMaterials,
                materialsCount: materialsCount,
                onOpenAttendance: onOpenAttendance,
                onOpenSitePhotos: onOpenSitePhotos,
                photosCount: photosCount,
                onLiveUpdate: onLiveUpdate,
              ),
              const SizedBox(height: 12),
              WorkspaceSection4Closing(
                onOpenWhatsApp: onOpenWhatsApp,
                onOpenChat: onOpenChat,
                onVoipCall: onVoipCall,
                onOpenHandoverPdf: onOpenHandoverPdf,
                onToggleFinished: onToggleFinished,
                isFinished: isFinished,
              ),
            ],
          ),
        ),
        if (onDelete != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.alertRed.withValues(alpha: 0.05),
                border: Border.all(color: AppColors.alertRed, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.alertRed, size: 18),
            ),
          ),
        ],
      ],
    );
  }
}
