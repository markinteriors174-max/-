import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';

class SiteMaterialQtyFields extends StatelessWidget {
  final TextEditingController ordCtrl;
  final TextEditingController delCtrl;
  final TextEditingController retCtrl;
  final TextEditingController priceCtrl;
  final String selectedUnit;
  final List<String> units;
  final ValueChanged<String?> onUnitChanged;
  final VoidCallback onChanged;

  const SiteMaterialQtyFields({
    super.key,
    required this.ordCtrl,
    required this.delCtrl,
    required this.retCtrl,
    required this.priceCtrl,
    required this.selectedUnit,
    required this.units,
    required this.onUnitChanged,
    required this.onChanged,
  });

  Widget _buildNumField(String label, TextEditingController ctrl, {String prefix = ''}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
        const SizedBox(height: 2),
        SizedBox(
          height: 36,
          child: TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12.5),
            decoration: InputDecoration(
              prefixText: prefix.isNotEmpty ? prefix : null,
              prefixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6)),
            ),
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ord = double.tryParse(ordCtrl.text.trim()) ?? 0.0;
    final del = double.tryParse(delCtrl.text.trim()) ?? 0.0;
    final ret = double.tryParse(retCtrl.text.trim()) ?? 0.0;
    final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;

    final netUsed = del > 0 ? (del - ret).clamp(0.0, double.infinity) : ord;
    final lineTotal = price > 0 ? (netUsed * price) : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildNumField('Ordered Qty', ordCtrl)),
            const SizedBox(width: 8),
            Expanded(child: _buildNumField('Delivered Qty', delCtrl)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildNumField('Returned Qty', retCtrl)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Unit (യൂണിറ്റ്)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 36,
                    child: DropdownButtonFormField<String>(
                      initialValue: units.contains(selectedUnit) ? selectedUnit : units.first,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                      ),
                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12),
                      items: units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: onUnitChanged,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildNumField('Unit Price / Rate (വില ₹)', priceCtrl, prefix: '₹ ')),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(top: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                    Text('₹ ${CalculatorUtils.formatIndianCurrency(lineTotal)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
