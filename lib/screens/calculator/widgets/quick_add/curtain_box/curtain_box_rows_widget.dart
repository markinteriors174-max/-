import 'package:flutter/material.dart';
import 'package:pcm_wayanad/theme/app_theme.dart';
import '../../../calculator_controller.dart';

class CurtainBoxRowsWidget extends StatelessWidget {
  final CalculatorController ctrl;
  final Color themeColor;
  final VoidCallback onChanged;

  const CurtainBoxRowsWidget({
    super.key,
    required this.ctrl,
    required this.themeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final effUnit = (ctrl.curtainBoxUnit.isNotEmpty ? ctrl.curtainBoxUnit : ctrl.unit).trim().toLowerCase();
    final unitLabel = (effUnit.contains('meter') || effUnit == 'm' || effUnit == 'sqm') ? 'm²' : 'SQFT';

    final pTop = double.tryParse(ctrl.curtainBoxTopController.text.replaceAll(',', '.')) ?? 0.0;
    final pDrop = double.tryParse(ctrl.curtainBoxWidthController.text.replaceAll(',', '.')) ?? 0.0;
    final pSides = ctrl.curtainBoxSideEndsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Primary Curtain Box (Length / Top / Drop)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _field(ctrl, ctrl.curtainBoxLengthController, 'LENGTH', cardColor: themeColor, onChanged: onChanged)),
            const SizedBox(width: 4),
            Expanded(child: _field(ctrl, ctrl.curtainBoxTopController, 'TOP', cardColor: themeColor, hintText: '0.45', onChanged: onChanged)),
            const SizedBox(width: 4),
            Expanded(child: _field(ctrl, ctrl.curtainBoxWidthController, 'DROP', cardColor: themeColor, hintText: '0.30', onChanged: onChanged)),
            const SizedBox(width: 4),
            Expanded(child: _field(ctrl, ctrl.curtainBoxQuantityController, 'QTY', cardColor: themeColor, hintText: '1', onChanged: onChanged)),
            const SizedBox(width: 4),
            Expanded(child: _field(ctrl, ctrl.curtainBoxAreaController, unitLabel, readOnly: true, cardColor: themeColor, onChanged: onChanged)),
          ],
        ),
        const SizedBox(height: 6),
        _buildSideEndsSelector(
          currentCount: pSides,
          top: pTop,
          drop: pDrop,
          unitLabel: unitLabel,
          onSelected: (val) {
            ctrl.curtainBoxSideEndsCount = val;
            onChanged();
            ctrl.updateLivePreview();
            ctrl.triggerAutoSave();
          },
        ),
        for (int i = 0; i < ctrl.extraCurtainBoxRows.length; i++) ...[
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _field(ctrl, ctrl.extraCurtainBoxRows[i].lengthController, 'LENGTH', cardColor: themeColor, onChanged: onChanged)),
              const SizedBox(width: 4),
              Expanded(child: _field(ctrl, ctrl.extraCurtainBoxRows[i].topController, 'TOP', cardColor: themeColor, hintText: '0.45', onChanged: onChanged)),
              const SizedBox(width: 4),
              Expanded(child: _field(ctrl, ctrl.extraCurtainBoxRows[i].dropController, 'DROP', cardColor: themeColor, hintText: '0.30', onChanged: onChanged)),
              const SizedBox(width: 4),
              Expanded(child: _field(ctrl, ctrl.extraCurtainBoxRows[i].quantityController, 'QTY', cardColor: themeColor, hintText: '1', onChanged: onChanged)),
              const SizedBox(width: 4),
              Expanded(child: _field(ctrl, ctrl.extraCurtainBoxRows[i].areaController, unitLabel, readOnly: true, cardColor: themeColor, onChanged: onChanged)),
              const SizedBox(width: 2),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                onPressed: () {
                  ctrl.extraCurtainBoxRows.removeAt(i);
                  onChanged();
                  ctrl.updateLivePreview();
                  ctrl.triggerAutoSave();
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildSideEndsSelector(
            currentCount: ctrl.extraCurtainBoxRows[i].sideEndsCount,
            top: double.tryParse(ctrl.extraCurtainBoxRows[i].topController.text.replaceAll(',', '.')) ?? 0.0,
            drop: double.tryParse(ctrl.extraCurtainBoxRows[i].dropController.text.replaceAll(',', '.')) ?? 0.0,
            unitLabel: unitLabel,
            onSelected: (val) {
              ctrl.extraCurtainBoxRows[i].sideEndsCount = val;
              onChanged();
              ctrl.updateLivePreview();
              ctrl.triggerAutoSave();
            },
          ),
        ],
      ],
    );
  }

  Widget _buildSideEndsSelector({
    required int currentCount,
    required double top,
    required double drop,
    required String unitLabel,
    required ValueChanged<int> onSelected,
  }) {
    final double sideArea = currentCount * (top * drop);
    String breakdownText = '';
    if (currentCount == 2) {
      breakdownText = 'Left & Right (2 sides): ${top.toStringAsFixed(2)} × ${drop.toStringAsFixed(2)} × 2 = ${sideArea.toStringAsFixed(2)} $unitLabel';
    } else if (currentCount == 1) {
      breakdownText = 'Side End (1 side): ${top.toStringAsFixed(2)} × ${drop.toStringAsFixed(2)} × 1 = ${sideArea.toStringAsFixed(2)} $unitLabel';
    } else {
      breakdownText = 'Wall-to-Wall (No side ends: 0.00 $unitLabel)';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Side Ends: ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(width: 4),
            ChoiceChip(
              label: const Text('Both (2)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              selected: currentCount == 2,
              selectedColor: themeColor.withValues(alpha: 0.3),
              backgroundColor: Colors.grey.shade200,
              labelStyle: TextStyle(color: currentCount == 2 ? themeColor : Colors.black87),
              onSelected: (_) => onSelected(2),
            ),
            const SizedBox(width: 4),
            ChoiceChip(
              label: const Text('1 Side', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              selected: currentCount == 1,
              selectedColor: themeColor.withValues(alpha: 0.3),
              backgroundColor: Colors.grey.shade200,
              labelStyle: TextStyle(color: currentCount == 1 ? themeColor : Colors.black87),
              onSelected: (_) => onSelected(1),
            ),
            const SizedBox(width: 4),
            ChoiceChip(
              label: const Text('None (0)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              selected: currentCount == 0,
              selectedColor: themeColor.withValues(alpha: 0.3),
              backgroundColor: Colors.grey.shade200,
              labelStyle: TextStyle(color: currentCount == 0 ? themeColor : Colors.black87),
              onSelected: (_) => onSelected(0),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          breakdownText,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple.shade900),
        ),
      ],
    );
  }

  Widget _field(CalculatorController ctrl, TextEditingController c, String l, {bool readOnly = false, String? hintText, Color? cardColor, required VoidCallback onChanged}) {
    return TextField(
      controller: c,
      readOnly: readOnly,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: AppStyles.inputDecoration(l).copyWith(
        fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
        filled: true,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: cardColor ?? Colors.grey.shade400, width: 1.8)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: cardColor ?? Colors.purple, width: 2.2)),
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 10),
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: readOnly ? Colors.grey.shade700 : Colors.black),
      onTap: readOnly ? null : () {
        if (c.text == '1' || c.text == '1.0' || c.text == '1.00' || l == 'QTY') {
          c.clear();
        } else {
          c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
        }
      },
      onChanged: readOnly ? null : (_) {
        onChanged();
        ctrl.updateLivePreview();
        ctrl.triggerAutoSave();
      },
    );
  }
}
