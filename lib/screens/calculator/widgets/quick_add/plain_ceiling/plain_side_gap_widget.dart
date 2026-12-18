import 'dart:math';
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/theme/app_theme.dart';
import '../../../calculator_controller.dart';
import '../quick_add_actions.dart';

class PlainSideGapWidget extends StatefulWidget {
  final CalculatorController ctrl;
  final Color cardColor;
  final VoidCallback onChanged;

  const PlainSideGapWidget({
    super.key,
    required this.ctrl,
    required this.cardColor,
    required this.onChanged,
  });

  @override
  State<PlainSideGapWidget> createState() => _PlainSideGapWidgetState();
}

class _PlainSideGapWidgetState extends State<PlainSideGapWidget> {
  CalculatorController get ctrl => widget.ctrl;

  @override
  Widget build(BuildContext context) {
    final double l = double.tryParse(ctrl.lengthController.text.replaceAll(',', '.')) ?? 0.0;
    final double w = double.tryParse(ctrl.widthController.text.replaceAll(',', '.')) ?? 0.0;
    final double gap = double.tryParse(ctrl.sideGapController.text.replaceAll(',', '.')) ?? 0.0;

    final isMetricMode = ctrl.unit.toLowerCase().contains('meter') ||
        ctrl.unit.toLowerCase() == 'm' ||
        ctrl.unit.toLowerCase() == 'sqm';
    final String unitLabel = isMetricMode ? 'm' : 'ft';

    double netL = l;
    double netW = w;
    if (ctrl.hasSideGap && gap > 0) {
      if (ctrl.sideGapSides == 4) {
        netL = max(0.0, l - (2 * gap));
        netW = max(0.0, w - (2 * gap));
      } else {
        netL = l;
        netW = max(0.0, w - (2 * gap));
      }
    }

    final bool canAddPerimeterCove = ctrl.hasSideGap && netL > 0 && netW > 0;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'Side Gap / Floating Ceiling (ചുറ്റും ഗ്യാപ്പ്)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF991B1B)),
                  ),
                  value: ctrl.hasSideGap,
                  activeThumbColor: widget.cardColor,
                  activeTrackColor: widget.cardColor.withValues(alpha: 0.4),
                  onChanged: (val) {
                    setState(() {
                      ctrl.hasSideGap = val;
                      if (val && ctrl.sideGapController.text.isEmpty) {
                        ctrl.sideGapController.text = isMetricMode ? '0.30' : '1.0';
                      }
                    });
                    ctrl.updateLivePreview();
                    ctrl.triggerAutoSave();
                    widget.onChanged();
                  },
                ),
              ),
              if (ctrl.hasSideGap) ...[
                const SizedBox(width: 6),
                SizedBox(
                  width: 85,
                  child: TextField(
                    controller: ctrl.sideGapController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: AppStyles.inputDecoration('GAP ($unitLabel)').copyWith(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    onChanged: (_) {
                      setState(() {});
                      ctrl.updateLivePreview();
                      ctrl.triggerAutoSave();
                      widget.onChanged();
                    },
                  ),
                ),
              ],
            ],
          ),
          if (ctrl.hasSideGap) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('Sides: ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                ChoiceChip(
                  label: const Text('4 Sides (All around)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  selected: ctrl.sideGapSides == 4,
                  selectedColor: widget.cardColor.withValues(alpha: 0.3),
                  backgroundColor: Colors.grey.shade200,
                  labelStyle: TextStyle(color: ctrl.sideGapSides == 4 ? widget.cardColor : Colors.black87),
                  onSelected: (_) {
                    setState(() => ctrl.sideGapSides = 4);
                    ctrl.updateLivePreview();
                    ctrl.triggerAutoSave();
                    widget.onChanged();
                  },
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text('2 Sides', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  selected: ctrl.sideGapSides == 2,
                  selectedColor: widget.cardColor.withValues(alpha: 0.3),
                  backgroundColor: Colors.grey.shade200,
                  labelStyle: TextStyle(color: ctrl.sideGapSides == 2 ? widget.cardColor : Colors.black87),
                  onSelected: (_) {
                    setState(() => ctrl.sideGapSides = 2);
                    ctrl.updateLivePreview();
                    ctrl.triggerAutoSave();
                    widget.onChanged();
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Net Plain Island: ${netL.toStringAsFixed(2)} × ${netW.toStringAsFixed(2)} $unitLabel (Gap: ${gap.toStringAsFixed(2)} $unitLabel)',
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF991B1B)),
            ),
            if (canAddPerimeterCove) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  icon: const Icon(Icons.add_task, size: 15),
                  label: const Text(
                    '+ Add Perimeter Cove Around Island (ചുറ്റും കോവ് ചേർക്കുക)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5),
                  ),
                  onPressed: () {
                    ctrl.hasCove = true;
                    ctrl.isCoveCeilingOn = true;
                    ctrl.coveUnit = ctrl.unit;
                    ctrl.coveLengthController.text = netL.toStringAsFixed(2);
                    ctrl.coveQuantityController.text = '2';
                    ctrl.coveLength2Controller.text = netW.toStringAsFixed(2);
                    ctrl.coveQuantity2Controller.text = '2';
                    if (ctrl.coveWidthController.text.isEmpty) ctrl.coveWidthController.text = '0.30';
                    if (ctrl.coveWidth2Controller.text.isEmpty) ctrl.coveWidth2Controller.text = '0.30';
                    QuickAddActions.toggleCove(ctrl, true);
                    ctrl.updateLivePreview();
                    ctrl.triggerAutoSave();
                    widget.onChanged();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✓ Perimeter Cove pre-filled for ${netL.toStringAsFixed(2)} × ${netW.toStringAsFixed(2)} Island!'),
                        backgroundColor: const Color(0xFFD97706),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
