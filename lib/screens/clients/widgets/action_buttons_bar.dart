import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'action_buttons/action_buttons_primary_row.dart';
import 'action_buttons/action_buttons_tracker_row.dart';
import 'action_buttons/action_buttons_workspace_row.dart';

class ActionButtonsBar extends StatelessWidget {
  final bool hasPin, isPinning, isFinished;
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ActionButtonsPrimaryRow(hasPin: hasPin, isPinning: isPinning, onPinLocation: onPinLocation, onOpenCalculator: onOpenCalculator, onLiveUpdate: onLiveUpdate, onOpenChat: onOpenChat, onOpenWhatsApp: onOpenWhatsApp, onVoipCall: onVoipCall),
              const SizedBox(height: 8),
              ActionButtonsWorkspaceRow(onOpenMaterials: onOpenMaterials, materialsCount: materialsCount, onOpenSitePhotos: onOpenSitePhotos, photosCount: photosCount, onOpenExtraWork: onOpenExtraWork, extraWorkTotal: extraWorkTotal, onOpenHandoverPdf: onOpenHandoverPdf),
              const SizedBox(height: 8),
              ActionButtonsTrackerRow(onOpenAttendance: onOpenAttendance, onOpenSheetQuality: onOpenSheetQuality, onOpenQrHistory: onOpenQrHistory, onOpenExpenses: onOpenExpenses, onOpenRentalDays: onOpenRentalDays, onOpenWages: onOpenWages, onOpenProfit: onOpenProfit, onOpenAgentCommission: onOpenAgentCommission, onOpenWorkerShare: onOpenWorkerShare, agentCommissionPaid: agentCommissionPaid, workerSharePaid: workerSharePaid, onToggleFinished: onToggleFinished, isFinished: isFinished),
            ],
          ),
        ),
        if (onDelete != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.alertRed.withValues(alpha: 0.05), border: Border.all(color: AppColors.alertRed, width: 1.5), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.delete_outline, color: AppColors.alertRed, size: 18)),
          ),
        ],
      ],
    );
  }
}
