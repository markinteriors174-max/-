import 'package:flutter/material.dart';
import 'package:pcm_wayanad/utils/calculator_utils.dart';
import '../../../calculator_controller.dart';

class CurtainBoxSummaryWidget extends StatelessWidget {
  final CalculatorController ctrl;
  final Color themeColor;
  final double totalSqFt;
  final double totalAmount;

  const CurtainBoxSummaryWidget({
    super.key,
    required this.ctrl,
    required this.themeColor,
    required this.totalSqFt,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    final effUnit = (ctrl.curtainBoxUnit.isNotEmpty ? ctrl.curtainBoxUnit : ctrl.unit).trim().toLowerCase();
    final String unitLabel = (effUnit.contains('meter') || effUnit == 'm' || effUnit == 'sqm') ? 'm²' : 'SQFT';
    final displayArea = unitLabel == 'm²' ? (totalSqFt / 10.7639104) : totalSqFt;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: themeColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              try {
                ctrl.updateLivePreview();
                ctrl.updateProjectTotals();
                await ctrl.saveToDatabase(showSnackBar: false);
                ctrl.updateLivePreview();
                ctrl.updateProjectTotals();
                ctrl.triggerAutoSave();
                ctrl.notifyUI();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✓ Curtain Box Details Saved & Applied!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to save to database: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            icon: const Icon(Icons.check_circle, size: 16),
            label: const Text('APPLY CURTAIN BOX DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3E5F5), // Light purple
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE1BEE7), width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.curtains_outlined, size: 17, color: Color(0xFF4A148C)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'CURTAIN BOX TOTAL: ₹${CalculatorUtils.formatIndianCurrency(totalAmount)}',
                        style: const TextStyle(
                          color: Color(0xFF4A148C),
                          fontWeight: FontWeight.w900,
                          fontSize: 16.5,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                'CURTAIN BOX AREA: ${CalculatorUtils.formatNumber(displayArea)} $unitLabel',
                style: const TextStyle(
                  color: Color(0xFF6A1B9A),
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
