import 'package:flutter/material.dart';
import '../../../../models/rate_tier.dart';
import '../../../../utils/calculator_utils.dart';
import '../../calculator_controller.dart';
import 'multi_rate_tier_dropdowns.dart';
import 'multi_rate_tier_pdf_pill.dart';

class MultiRateTierCard extends StatelessWidget {
  final RateTier tier;
  final int index;
  final CalculatorController ctrl;
  final Map<String, TextEditingController> rateControllers;
  final VoidCallback onStateChanged;

  const MultiRateTierCard({
    super.key,
    required this.tier,
    required this.index,
    required this.ctrl,
    required this.rateControllers,
    required this.onStateChanged,
  });

  Color _getTierColor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('base') || lower.contains('economy')) return const Color(0xFF2563EB);
    if (lower.contains('premium') || lower.contains('gold')) return const Color(0xFFD97706);
    if (lower.contains('luxury') || lower.contains('platinum')) return const Color(0xFF9333EA);
    return const Color(0xFF0D9488);
  }

  TextEditingController _getRateController(RateTier tier) {
    if (!rateControllers.containsKey(tier.id)) {
      rateControllers[tier.id] = TextEditingController(text: tier.rate > 0 ? (tier.rate % 1 == 0 ? tier.rate.toInt().toString() : tier.rate.toString()) : '105');
    } else {
      final currentText = rateControllers[tier.id]!.text;
      final expectedText = tier.rate % 1 == 0 ? tier.rate.toInt().toString() : tier.rate.toString();
      if (currentText != expectedText && double.tryParse(currentText) != tier.rate) {
        rateControllers[tier.id]!.text = expectedText;
      }
    }
    return rateControllers[tier.id]!;
  }

  @override
  Widget build(BuildContext context) {
    final isPdfSelected = ctrl.selectedTierIds.contains(tier.id) || ctrl.selectedTierIds.contains(tier.name) || tier.isSelected;
    final isActiveRate = (ctrl.selectedTier == tier.name || ctrl.selectedTier == tier.id);
    final tierColor = _getTierColor(tier.name);

    final double totalSqFt = (ctrl.projectTotalAreaSqFt > 0) ? ctrl.projectTotalAreaSqFt : (ctrl.currentItems.isNotEmpty ? ctrl.currentItems.fold(0.0, (s, i) => s + (i.area > 0 ? i.area : (i.length * i.width))) : (ctrl.projectTotalAmount > 0 ? ctrl.projectTotalAmount / 95.0 : 1.0));
    double tierRate = tier.rate > 0 ? tier.rate : (tier.name.toLowerCase().contains('base') ? 70.0 : (tier.name.toLowerCase().contains('premium') ? 110.0 : (tier.name.toLowerCase().contains('luxury') ? 180.0 : 95.0)));
    double tierTotal = totalSqFt * tierRate;
    if (ctrl.projectTotalAmount > 0 && tierTotal < ctrl.projectTotalAmount) {
      tierTotal = ctrl.projectTotalAmount * (tierRate / 95.0);
      if (tierTotal < ctrl.projectTotalAmount) tierTotal = ctrl.projectTotalAmount;
    }

    return Container(
      width: 248,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActiveRate ? tierColor : const Color(0xFFE2E8F0), width: isActiveRate ? 1.8 : 1.0),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isActiveRate ? 0.08 : 0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Container(width: 8, height: 16, decoration: BoxDecoration(color: tierColor, borderRadius: BorderRadius.circular(4))), const SizedBox(width: 6), Text(tier.name, style: TextStyle(color: tierColor, fontWeight: FontWeight.w900, fontSize: 13.5))]),
              if (isActiveRate) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: tierColor, borderRadius: BorderRadius.circular(4)), child: const Text('ACTIVE', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Rate: ', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: TextField(
                    controller: _getRateController(tier),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12),
                    decoration: InputDecoration(prefixText: '₹ ', prefixStyle: TextStyle(color: tierColor, fontWeight: FontWeight.w900, fontSize: 11), contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: tierColor, width: 1.6))),
                    onChanged: (val) {
                      final cleanVal = val.trim().replaceFirst(RegExp(r'^0+(?=\d)'), '');
                      final newRate = double.tryParse(cleanVal.isEmpty ? '0' : cleanVal) ?? 0.0;
                      tier.rate = newRate;
                      if (isActiveRate) ctrl.rateController.text = newRate.toString();
                      ctrl.updateLivePreview(); ctrl.notifyUI(); ctrl.triggerAutoSave(); onStateChanged();
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          MultiRateTierDropdowns(tier: tier, ctrl: ctrl, onStateChanged: onStateChanged),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Quick: ', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
              Expanded(
                child: Wrap(
                  spacing: 4,
                  children: [for (final preset in [70, 110, 145, 180]) InkWell(onTap: () { tier.rate = preset.toDouble(); rateControllers[tier.id]?.text = preset.toString(); if (isActiveRate) ctrl.rateController.text = preset.toString(); ctrl.updateLivePreview(); ctrl.notifyUI(); ctrl.triggerAutoSave(); onStateChanged(); }, borderRadius: BorderRadius.circular(4), child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFCBD5E1))), child: Text('$preset', style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Color(0xFF334155)))))],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total:', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)), Text('₹ ${CalculatorUtils.formatIndianCurrency(tierTotal)}', style: TextStyle(color: tierColor, fontSize: 13, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: MultiRateTierPdfPill(isPdfOn: isPdfSelected, onToggle: () { ctrl.toggleTierSelection(tier.id.isNotEmpty ? tier.id : tier.name); onStateChanged(); })),
              const SizedBox(width: 6),
              SizedBox(
                height: 38,
                child: ElevatedButton(
                  onPressed: () { ctrl.selectTier(tier.name); ctrl.rateController.text = tier.rate.toString(); ctrl.updateLivePreview(); ctrl.notifyUI(); onStateChanged(); },
                  style: ElevatedButton.styleFrom(backgroundColor: isActiveRate ? tierColor : const Color(0xFFF1F5F9), foregroundColor: isActiveRate ? Colors.white : const Color(0xFF475569), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: Text(isActiveRate ? 'ACTIVE' : 'USE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: isActiveRate ? Colors.white : const Color(0xFF475569))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
