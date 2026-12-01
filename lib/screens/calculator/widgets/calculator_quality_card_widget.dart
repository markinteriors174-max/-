import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../calculator_controller.dart';
import '../../clients/widgets/sheet_quality_dialog_helper.dart';
import '../../../models/quotation.dart';
import 'package:intl/intl.dart';

class CalculatorQualityCardWidget extends StatelessWidget {
  final CalculatorController ctrl;
  final VoidCallback onStateChanged;

  const CalculatorQualityCardWidget({
    super.key,
    required this.ctrl,
    required this.onStateChanged,
  });

  void _openSetup(BuildContext context) {
    final currentQuota = Quotation(
      id: ctrl.activeProjectId,
      unitNumber: ctrl.unitNumberController.text.trim().isNotEmpty ? ctrl.unitNumberController.text.trim() : 'PCM-SITE-DRAFT',
      clientName: ctrl.clientNameController.text.trim().isEmpty ? 'SITE DRAFT' : ctrl.clientNameController.text.trim(),
      clientPhone: ctrl.clientPhoneController.text.trim(),
      clientLocation: ctrl.clientLocationController.text.trim(),
      date: DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()),
      totalAmount: ctrl.projectTotalAmount,
      paidAmount: ctrl.currentPayments.fold(0.0, (s, p) => s + p.amount),
      balanceAmount: ctrl.balanceAmount,
      items: List.from(ctrl.currentItems),
      payments: ctrl.currentPayments,
      sheetName: ctrl.activeSheetName,
      companyBrand: ctrl.activeCompanyBrand,
      sheetWidth: ctrl.activeSheetWidth,
      sheetLength: ctrl.activeSheetLength,
      sheetThickness: ctrl.activeSheetThickness,
      fireResistance: ctrl.activeFireResistance,
      moistureResistance: ctrl.activeMoistureResistance,
      companyWarranty: ctrl.activeCompanyWarranty,
      qualitySummary: ctrl.activeQualitySummary,
      isWaterproof: ctrl.activeIsWaterproof,
      isFireResistant: ctrl.activeIsFireResistant,
      channelBrand: ctrl.activeChannelBrand,
      channelWidth: ctrl.activeChannelWidth,
      channelLength: ctrl.activeChannelLength,
      channelThickness: ctrl.activeChannelThickness,
      isChannelRustProof: ctrl.activeIsChannelRustProof,
      channelAntiRustStatus: ctrl.activeChannelAntiRustStatus,
      channelBrandQuality: ctrl.activeChannelBrandQuality,
      includeQualityInPdf: ctrl.includeQualityInPdf,
    );

    SheetQualityDialogHelper.showSheetQualityDialog(
      context,
      currentQuota,
      (updated) {
        ctrl.activeSheetName = updated.sheetName ?? ctrl.activeSheetName;
        ctrl.activeCompanyBrand = updated.companyBrand ?? ctrl.activeCompanyBrand;
        ctrl.activeSheetWidth = updated.sheetWidth ?? ctrl.activeSheetWidth;
        ctrl.activeSheetLength = updated.sheetLength ?? ctrl.activeSheetLength;
        ctrl.activeSheetThickness = updated.sheetThickness ?? ctrl.activeSheetThickness;
        ctrl.activeFireResistance = updated.fireResistance ?? ctrl.activeFireResistance;
        ctrl.activeMoistureResistance = updated.moistureResistance ?? ctrl.activeMoistureResistance;
        ctrl.activeCompanyWarranty = updated.companyWarranty ?? ctrl.activeCompanyWarranty;
        ctrl.activeQualitySummary = updated.qualitySummary ?? ctrl.activeQualitySummary;
        ctrl.activeIsWaterproof = updated.isWaterproof;
        ctrl.activeIsFireResistant = updated.isFireResistant;

        ctrl.activeChannelBrand = updated.channelBrand ?? ctrl.activeChannelBrand;
        ctrl.activeChannelWidth = updated.channelWidth ?? ctrl.activeChannelWidth;
        ctrl.activeChannelLength = updated.channelLength ?? ctrl.activeChannelLength;
        ctrl.activeChannelThickness = updated.channelThickness ?? ctrl.activeChannelThickness;
        ctrl.activeIsChannelRustProof = updated.isChannelRustProof;
        ctrl.activeChannelAntiRustStatus = updated.channelAntiRustStatus ?? ctrl.activeChannelAntiRustStatus;
        ctrl.activeChannelBrandQuality = updated.channelBrandQuality ?? ctrl.activeChannelBrandQuality;
        ctrl.includeQualityInPdf = updated.includeQualityInPdf;

        ctrl.updateProjectTotals();
        ctrl.triggerAutoSave();
        ctrl.notifyUI();
        onStateChanged();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF5FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC084FC), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(Icons.layers_outlined, color: Color(0xFF7E22CE), size: 18),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'SHEET & CHANNEL QUALITY',
                        style: TextStyle(color: Color(0xFF7E22CE), fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.8),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => _openSetup(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC084FC),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('CONFIGURE', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 28,
                    child: FittedBox(
                      fit: BoxFit.fill,
                      child: Switch(
                        value: ctrl.includeQualityInPdf,
                        activeThumbColor: AppColors.resultGreen,
                        onChanged: (val) {
                          ctrl.includeQualityInPdf = val;
                          ctrl.triggerAutoSave();
                          ctrl.notifyUI();
                          onStateChanged();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('• Board: ${ctrl.activeSheetName} (${ctrl.activeCompanyBrand}) • ${ctrl.activeSheetWidth} × ${ctrl.activeSheetLength} • ${ctrl.activeSheetThickness}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text('• Channel: ${ctrl.activeChannelBrand} • ${ctrl.activeChannelWidth} × ${ctrl.activeChannelLength} • ${ctrl.activeChannelThickness}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Color(0xFF0369A1))),
          const SizedBox(height: 2),
          Text('• Warranty: ${ctrl.activeCompanyWarranty}', style: const TextStyle(fontSize: 9.5, color: Colors.black87)),
          const Divider(height: 16, thickness: 0.8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ctrl.includeQualityInPdf ? '✓ Quality Section Included in PDF' : '✕ Quality Section Excluded from PDF',
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: ctrl.includeQualityInPdf ? const Color(0xFF15803D) : const Color(0xFFDC2626)),
              ),
              Switch(
                value: ctrl.includeQualityInPdf,
                activeThumbColor: AppColors.resultGreen,
                onChanged: (val) {
                  ctrl.includeQualityInPdf = val;
                  ctrl.triggerAutoSave();
                  ctrl.notifyUI();
                  onStateChanged();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
