import 'package:flutter/material.dart';
import '../../calculator/calculator_controller.dart';
import '../../../models/quotation.dart';
import '../../../utils/calculator_utils.dart';
import 'calculator_edit_measurement_dialog.dart';

class CalculatorSqftBreakdownWidget extends StatelessWidget {
  final CalculatorController ctrl;
  final VoidCallback onUpdated;

  const CalculatorSqftBreakdownWidget({super.key, required this.ctrl, required this.onUpdated});

  void _openEdit(BuildContext context, QuotationItem item, int index) {
    showDialog(
      context: context,
      builder: (_) => CalculatorEditMeasurementDialog(
        ctrl: ctrl,
        item: item,
        index: index,
        onSaved: onUpdated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = ctrl.currentItems;
    if (items.isEmpty) return const SizedBox.shrink();

    final bool isMetricMode = ctrl.unit.toLowerCase().contains('meter') || ctrl.unit.toLowerCase() == 'm' || ctrl.unit.toLowerCase() == 'sqm';
    final String unitLabel = isMetricMode ? 'm²' : 'SQFT';
    final String titleText = isMetricMode ? 'ROOM & DESIGN m² BREAKDOWN' : 'ROOM & DESIGN SQFT BREAKDOWN';

    final totalSqFt = ctrl.projectTotalAreaSqFt > 0 ? ctrl.projectTotalAreaSqFt : items.fold(0.0, (s, i) => s + CalculatorUtils.getNormalizedAreaSqFt(i));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(titleText, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.8)),
              Text('${items.length} Entries', style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: Row(
                children: items.asMap().entries.map((entry) {
                  final i = entry.value;
                  final area = CalculatorUtils.getNormalizedAreaSqFt(i);
                  final pct = totalSqFt > 0 ? (area / totalSqFt).clamp(0.0, 1.0) : (1.0 / items.length);
                  final colors = [Colors.blue, Colors.green, Colors.amber, Colors.purple, Colors.orange, Colors.teal];
                  return Expanded(
                    flex: (pct * 100).round() > 0 ? (pct * 100).round() : 1,
                    child: Container(color: colors[entry.key % colors.length]),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final i = entry.value;
            final area = CalculatorUtils.getNormalizedAreaSqFt(i);
            final pct = totalSqFt > 0 ? (area / totalSqFt) * 100 : 0.0;
            return InkWell(
              onTap: () => _openEdit(context, i, index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${i.roomName} (${i.designName})', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 11)),
                          Text('${i.length}x${i.width} ${i.unit} • Qty: ${i.quantity}', style: const TextStyle(color: Colors.grey, fontSize: 9.5)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${area.toStringAsFixed(2)} $unitLabel (${pct.toStringAsFixed(1)}%)', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w900, fontSize: 11)),
                        Text('₹${CalculatorUtils.formatIndianCurrency(i.amount)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
