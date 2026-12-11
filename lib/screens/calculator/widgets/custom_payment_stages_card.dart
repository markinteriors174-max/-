import 'package:flutter/material.dart';
import '../../../services/pdf_utils/pdf_advance_stage_helper.dart';
import '../../../theme/app_theme.dart';

class CustomPaymentStagesCard extends StatefulWidget {
  final double payableTotal;
  final double? stage1Amount;
  final double? stage2Amount;
  final void Function(double? stage1, double? stage2) onChanged;

  const CustomPaymentStagesCard({super.key, required this.payableTotal, this.stage1Amount, this.stage2Amount, required this.onChanged});

  @override
  State<CustomPaymentStagesCard> createState() => _CustomPaymentStagesCardState();
}

class _CustomPaymentStagesCardState extends State<CustomPaymentStagesCard> {
  final _s1Ctrl = TextEditingController();
  final _s2Ctrl = TextEditingController();
  final _s3Ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncControllers(widget.stage1Amount, widget.stage2Amount);
  }

  @override
  void dispose() {
    _s1Ctrl.dispose();
    _s2Ctrl.dispose();
    _s3Ctrl.dispose();
    super.dispose();
  }

  void _syncControllers(double? s1, double? s2) {
    final d = PdfAdvanceStageData.compute(grandTotal: widget.payableTotal, totalPaidAmount: 0, remainingTotal: widget.payableTotal, customAdvanceAmount: s1, customInstallAmount: s2);
    if (s1 != null) _s1Ctrl.text = d.effectiveAdvanceAmt.toStringAsFixed(0);
    if (s2 != null) _s2Ctrl.text = d.installationStageAmt.toStringAsFixed(0);
    if (s1 != null || s2 != null) _s3Ctrl.text = d.finalStageAmt.toStringAsFixed(0);
  }

  void _onBox1Changed(String v) {
    final t = widget.payableTotal > 0 ? widget.payableTotal : 0.0;
    final a1 = (double.tryParse(v.trim()) ?? 0.0).clamp(0.0, t);
    final rem = (t - a1).clamp(0.0, t);
    final a2 = double.parse((rem * (30.0 / 45.0)).toStringAsFixed(0));
    final a3 = (rem - a2).clamp(0.0, rem);
    _s2Ctrl.text = a2.toStringAsFixed(0);
    _s3Ctrl.text = a3.toStringAsFixed(0);
    widget.onChanged(v.trim().isEmpty ? null : a1, v.trim().isEmpty ? null : a2);
    setState(() {});
  }

  void _onBox2Changed(String v) {
    final t = widget.payableTotal > 0 ? widget.payableTotal : 0.0;
    final a1 = (double.tryParse(_s1Ctrl.text.trim()) ?? (t * 0.55)).clamp(0.0, t);
    final rem = (t - a1).clamp(0.0, t);
    final a2 = (double.tryParse(v.trim()) ?? 0.0).clamp(0.0, rem);
    final a3 = (rem - a2).clamp(0.0, rem);
    _s3Ctrl.text = a3.toStringAsFixed(0);
    widget.onChanged(a1, v.trim().isEmpty ? null : a2);
    setState(() {});
  }

  void _onBox3Changed(String v) {
    final t = widget.payableTotal > 0 ? widget.payableTotal : 0.0;
    final a1 = (double.tryParse(_s1Ctrl.text.trim()) ?? (t * 0.55)).clamp(0.0, t);
    final rem = (t - a1).clamp(0.0, t);
    final a3 = (double.tryParse(v.trim()) ?? 0.0).clamp(0.0, rem);
    final a2 = (rem - a3).clamp(0.0, rem);
    _s2Ctrl.text = a2.toStringAsFixed(0);
    widget.onChanged(a1, a2);
    setState(() {});
  }

  void _reset() {
    _s1Ctrl.clear();
    _s2Ctrl.clear();
    _s3Ctrl.clear();
    widget.onChanged(null, null);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final d = PdfAdvanceStageData.compute(grandTotal: widget.payableTotal, totalPaidAmount: 0, remainingTotal: widget.payableTotal, customAdvanceAmount: widget.stage1Amount, customInstallAmount: widget.stage2Amount);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border.withValues(alpha: 0.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Flexible(child: Text('Custom Payment Stages (₹)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: AppColors.border))),
          TextButton(onPressed: _reset, style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: const Text('Reset (55% / 30% / 15%)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: TextField(controller: _s1Ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: _onBox1Changed, decoration: InputDecoration(labelText: '1. Advance (${d.advancePercentLabel})', labelStyle: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.w800, fontSize: 11), hintText: d.auto55Amt.toStringAsFixed(0), prefixText: '₹ ', filled: true, fillColor: Colors.amber.shade50, isDense: true, enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber.shade700)), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber.shade900, width: 1.6))))),
          const SizedBox(width: 6),
          Expanded(child: TextField(controller: _s2Ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: _onBox2Changed, decoration: InputDecoration(labelText: '2. Install (${d.installPercentLabel})', labelStyle: TextStyle(color: Colors.teal.shade800, fontWeight: FontWeight.w800, fontSize: 11), hintText: d.installationStageAmt.toStringAsFixed(0), prefixText: '₹ ', filled: true, fillColor: Colors.teal.shade50, isDense: true, enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.teal.shade600)), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.teal.shade800, width: 1.6))))),
          const SizedBox(width: 6),
          Expanded(child: TextField(controller: _s3Ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: _onBox3Changed, decoration: InputDecoration(labelText: '3. Final (${d.finalPercentLabel})', labelStyle: TextStyle(color: Colors.indigo.shade800, fontWeight: FontWeight.w800, fontSize: 11), hintText: d.finalStageAmt.toStringAsFixed(0), prefixText: '₹ ', filled: true, fillColor: Colors.indigo.shade50, isDense: true, enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.indigo.shade600)), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.indigo.shade800, width: 1.6))))),
        ]),
      ]),
    );
  }
}
