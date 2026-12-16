import 'package:flutter/material.dart';
import '../../../models/quotation.dart';
import '../../calculator/calculator_controller.dart';
import '../../calculator/units/calculator_unit_helper.dart';
import '../../../utils/pcm_math_engine.dart';
import '../../../theme/app_theme.dart';

class CalculatorEditMeasurementDialog extends StatefulWidget {
  final CalculatorController ctrl;
  final QuotationItem item;
  final int index;
  final VoidCallback onSaved;

  const CalculatorEditMeasurementDialog({
    super.key,
    required this.ctrl,
    required this.item,
    required this.index,
    required this.onSaved,
  });

  @override
  State<CalculatorEditMeasurementDialog> createState() => _CalculatorEditMeasurementDialogState();
}

class _CalculatorEditMeasurementDialogState extends State<CalculatorEditMeasurementDialog> {
  late final TextEditingController _lenCtrl;
  late final TextEditingController _widCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _rateCtrl;
  late String _selectedUnit;

  @override
  void initState() {
    super.initState();
    _lenCtrl = TextEditingController(text: widget.item.length.toString());
    _widCtrl = TextEditingController(text: widget.item.width.toString());
    _qtyCtrl = TextEditingController(text: widget.item.quantity.toString());
    _rateCtrl = TextEditingController(text: widget.item.rate.toString());
    _selectedUnit = widget.item.unit.isNotEmpty ? widget.item.unit : 'Meter';
  }

  @override
  void dispose() {
    _lenCtrl.dispose();
    _widCtrl.dispose();
    _qtyCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = double.tryParse(_lenCtrl.text) ?? 0;
    final w = double.tryParse(_widCtrl.text) ?? 0;
    final q = double.tryParse(_qtyCtrl.text) ?? 1;
    final r = double.tryParse(_rateCtrl.text) ?? 105;
    final calculatedSqFt = PcmMathEngine.calculateAreaSqFt(length: l, width: w, quantity: q, unit: _selectedUnit);
    final calculatedAmount = calculatedSqFt * r;

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text('Edit: ${widget.item.roomName}', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Calculated SQFT: ${calculatedSqFt.toStringAsFixed(2)} | Total: ₹${calculatedAmount.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(controller: _lenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Length'), onChanged: (_) => setState(() {})),
            TextField(controller: _widCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Width / Diameter'), onChanged: (_) => setState(() {})),
            TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity'), onChanged: (_) => setState(() {})),
            TextField(controller: _rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate per SQFT (₹)'), onChanged: (_) => setState(() {})),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: CalculatorUnitHelper.availableUnits.contains(_selectedUnit) ? _selectedUnit : 'Meter',
              items: CalculatorUnitHelper.availableUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
              onChanged: (v) => setState(() => _selectedUnit = v ?? 'Meter'),
              decoration: const InputDecoration(labelText: 'Unit'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL', style: TextStyle(color: Colors.black54))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white),
          onPressed: () {
            final updatedItem = widget.item.copyWith(
              length: l,
              width: w,
              quantity: q,
              rate: r,
              unit: _selectedUnit,
              area: calculatedSqFt,
              amount: calculatedAmount,
            );
            if (widget.index >= 0 && widget.index < widget.ctrl.currentItems.length) {
              widget.ctrl.currentItems[widget.index] = updatedItem;
              widget.ctrl.updateProjectTotals();
              widget.ctrl.triggerAutoSave();
              widget.onSaved();
            }
            Navigator.pop(context);
          },
          child: const Text('SAVE CHANGES'),
        ),
      ],
    );
  }
}
