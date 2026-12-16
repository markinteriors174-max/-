import 'package:flutter/material.dart';
import '../../../calculator_controller.dart';
import '../../../units/calculator_unit_helper.dart';
import 'package:pcm_wayanad/utils/pcm_math_engine.dart';
import '../quick_add_unit_rate_selector.dart';
import 'curtain_box_rows_widget.dart';
import 'curtain_box_summary_widget.dart';

class CurtainBoxWidget extends StatefulWidget {
  final CalculatorController ctrl;
  final bool isActive;
  final ValueChanged<bool> onToggle;

  const CurtainBoxWidget({
    super.key,
    required this.ctrl,
    required this.isActive,
    required this.onToggle,
  });

  @override
  State<CurtainBoxWidget> createState() => _CurtainBoxWidgetState();
}

class _CurtainBoxWidgetState extends State<CurtainBoxWidget> {
  CalculatorController get ctrl => widget.ctrl;

  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.ctrl.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const themeColor = Color(0xFF6A1B9A); // Royal Purple

    final unit = CalculatorUnitHelper.availableUnits.contains(ctrl.curtainBoxUnit) ? ctrl.curtainBoxUnit : ctrl.unit;
    final double areaFactor = PcmMathEngine.getUnitConversionFactor(unit);

    final primaryL = double.tryParse(ctrl.curtainBoxLengthController.text.replaceAll(',', '.')) ?? 0.0;
    final primaryTop = double.tryParse(ctrl.curtainBoxTopController.text.replaceAll(',', '.')) ?? 0.0;
    final primaryDrop = double.tryParse(ctrl.curtainBoxWidthController.text.replaceAll(',', '.')) ?? 0.0;
    final primaryQText = ctrl.curtainBoxQuantityController.text.trim();
    final primaryQ = primaryQText.isEmpty ? 1.0 : (double.tryParse(primaryQText.replaceAll(',', '.')) ?? 1.0);
    final primarySides = ctrl.curtainBoxSideEndsCount;

    final primaryTopArea = primaryL * primaryTop;
    final primaryDropArea = primaryL * primaryDrop;
    final primarySideEndsArea = primarySides * (primaryTop * primaryDrop);
    final primaryRawArea = (primaryTopArea + primaryDropArea + primarySideEndsArea) * primaryQ;
    final primarySqFt = primaryRawArea * areaFactor;

    ctrl.curtainBoxAreaController.text = (ctrl.isMetric ? primaryRawArea : primarySqFt) > 0
        ? (ctrl.isMetric ? primaryRawArea : primarySqFt).toStringAsFixed(2)
        : '';

    double extraRowsSqFtSum = 0.0;
    for (var r in ctrl.extraCurtainBoxRows) {
      final l = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
      final top = double.tryParse(r.topController.text.replaceAll(',', '.')) ?? 0.0;
      final drop = double.tryParse(r.dropController.text.replaceAll(',', '.')) ?? 0.0;
      final qText = r.quantityController.text.trim();
      final q = qText.isEmpty ? 1.0 : (double.tryParse(qText.replaceAll(',', '.')) ?? 1.0);
      final sides = r.sideEndsCount;

      final rawRowArea = ((l * top) + (l * drop) + (sides * top * drop)) * q;
      final rowSqFt = rawRowArea * areaFactor;
      r.areaController.text = (ctrl.isMetric ? rawRowArea : rowSqFt) > 0
          ? (ctrl.isMetric ? rawRowArea : rowSqFt).toStringAsFixed(2)
          : '';
      extraRowsSqFtSum += rowSqFt;
    }

    final lipW = double.tryParse(ctrl.curtainBoxLipWidthController.text.replaceAll(',', '.')) ?? 0.0;
    double primaryLipRaw = ctrl.curtainBoxHasCoveLip ? (primaryL * lipW * primaryQ) : 0.0;
    double extraLipRawSum = 0.0;
    for (var r in ctrl.extraCurtainBoxRows) {
      final l = double.tryParse(r.lengthController.text.replaceAll(',', '.')) ?? 0.0;
      final qText = r.quantityController.text.trim();
      final q = qText.isEmpty ? 1.0 : (double.tryParse(qText.replaceAll(',', '.')) ?? 1.0);
      if (ctrl.curtainBoxHasCoveLip) {
        extraLipRawSum += l * lipW * q;
      }
    }
    final totalLipSqFt = (primaryLipRaw + extraLipRawSum) * areaFactor;

    final totalSqFt = primarySqFt + extraRowsSqFtSum + totalLipSqFt;
    final rate = double.tryParse(ctrl.curtainBoxRateController.text.replaceAll(',', '.')) ?? 105.0;
    final totalAmount = PcmMathEngine.calculateAmount(areaSqFt: totalSqFt, rate: rate);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: themeColor, width: widget.isActive ? 2.0 : 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SwitchListTile(
                  title: const Text('Curtain Box', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF1E293B))),
                  value: widget.isActive,
                  activeThumbColor: themeColor,
                  activeTrackColor: themeColor.withValues(alpha: 0.4),
                  onChanged: widget.onToggle,
                ),
              ),
              if (widget.isActive)
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: themeColor, borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.add, color: Colors.white, size: 18),
                  ),
                  tooltip: 'Add Row',
                  onPressed: () {
                    setState(() {
                      ctrl.extraCurtainBoxRows.add(CurtainBoxRow());
                    });
                    ctrl.updateLivePreview();
                  },
                ),
              const SizedBox(width: 8),
            ],
          ),
          if (widget.isActive) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QuickAddUnitRateSelector(
                    ctrl: ctrl,
                    rateController: ctrl.curtainBoxRateController,
                    currentUnit: ctrl.curtainBoxUnit,
                    borderColor: themeColor,
                    onUnitChanged: (v) {
                      if (v != null) {
                        setState(() {
                          ctrl.curtainBoxUnit = v;
                          ctrl.unit = v;
                        });
                        ctrl.updateLivePreview();
                        ctrl.notifyUI();
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  CurtainBoxRowsWidget(
                    ctrl: ctrl,
                    themeColor: themeColor,
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E5F5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE1BEE7)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: const Text(
                              'Cove Strip Light Lip (സ്ട്രിപ്പ് ലൈറ്റ് കോവ്)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF4A148C)),
                            ),
                            value: ctrl.curtainBoxHasCoveLip,
                            activeThumbColor: themeColor,
                            activeTrackColor: themeColor.withValues(alpha: 0.4),
                            onChanged: (val) {
                              setState(() {
                                ctrl.curtainBoxHasCoveLip = val;
                                if (val && ctrl.curtainBoxLipWidthController.text.isEmpty) {
                                  ctrl.curtainBoxLipWidthController.text = '0.15';
                                }
                              });
                              ctrl.updateLivePreview();
                              ctrl.triggerAutoSave();
                            },
                          ),
                        ),
                        if (ctrl.curtainBoxHasCoveLip) ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 100,
                            child: TextField(
                              controller: ctrl.curtainBoxLipWidthController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: 'LIP/COVE W',
                                hintText: '0.15',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              onChanged: (_) {
                                setState(() {});
                                ctrl.updateLivePreview();
                                ctrl.triggerAutoSave();
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  CurtainBoxSummaryWidget(
                    ctrl: ctrl,
                    themeColor: themeColor,
                    totalSqFt: totalSqFt,
                    totalAmount: totalAmount,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
