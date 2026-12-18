import 'package:flutter/material.dart';
import '../../../services/pdf_utils/pdf_advance_stage_helper.dart';
import '../../../theme/app_theme.dart';

class CustomPaymentStagesCard extends StatefulWidget {
  final double payableTotal;
  final double? stage1Amount;
  final double? stage2Amount;
  final bool showAdvanceStage;
  final bool showInstallStage;
  final bool showFinalStage;
  final void Function(double? stage1, double? stage2, bool showAdv, bool showInst, bool showFinal) onChanged;

  const CustomPaymentStagesCard({
    super.key,
    required this.payableTotal,
    this.stage1Amount,
    this.stage2Amount,
    this.showAdvanceStage = true,
    this.showInstallStage = true,
    this.showFinalStage = true,
    required this.onChanged,
  });

  @override
  State<CustomPaymentStagesCard> createState() => _CustomPaymentStagesCardState();
}

class _CustomPaymentStagesCardState extends State<CustomPaymentStagesCard> {
  final _s1Ctrl = TextEditingController();
  final _s2Ctrl = TextEditingController();
  final _s3Ctrl = TextEditingController();
  late bool _showAdv;
  late bool _showInst;
  late bool _showFin;

  @override
  void initState() {
    super.initState();
    _showAdv = widget.showAdvanceStage;
    _showInst = widget.showInstallStage;
    _showFin = widget.showFinalStage;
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

  void _notify() {
    final a1 = double.tryParse(_s1Ctrl.text.trim());
    final a2 = double.tryParse(_s2Ctrl.text.trim());
    widget.onChanged(a1, a2, _showAdv, _showInst, _showFin);
  }

  void _onBox1Changed(String v) {
    final t = widget.payableTotal > 0 ? widget.payableTotal : 0.0;
    final a1 = (double.tryParse(v.trim()) ?? 0.0).clamp(0.0, t);
    final rem = (t - a1).clamp(0.0, t);
    final a2 = double.parse((rem * (30.0 / 45.0)).toStringAsFixed(0));
    final a3 = (rem - a2).clamp(0.0, rem);
    _s2Ctrl.text = a2.toStringAsFixed(0);
    _s3Ctrl.text = a3.toStringAsFixed(0);
    _notify();
    setState(() {});
  }

  void _onBox2Changed(String v) {
    final t = widget.payableTotal > 0 ? widget.payableTotal : 0.0;
    final a1 = (double.tryParse(_s1Ctrl.text.trim()) ?? (t * 0.55)).clamp(0.0, t);
    final rem = (t - a1).clamp(0.0, t);
    final a2 = (double.tryParse(v.trim()) ?? 0.0).clamp(0.0, rem);
    final a3 = (rem - a2).clamp(0.0, rem);
    _s3Ctrl.text = a3.toStringAsFixed(0);
    _notify();
    setState(() {});
  }

  void _onBox3Changed(String v) {
    final t = widget.payableTotal > 0 ? widget.payableTotal : 0.0;
    final a1 = (double.tryParse(_s1Ctrl.text.trim()) ?? (t * 0.55)).clamp(0.0, t);
    final rem = (t - a1).clamp(0.0, t);
    final a3 = (double.tryParse(v.trim()) ?? 0.0).clamp(0.0, rem);
    final a2 = (rem - a3).clamp(0.0, rem);
    _s2Ctrl.text = a2.toStringAsFixed(0);
    _notify();
    setState(() {});
  }

  void _reset() {
    _s1Ctrl.clear();
    _s2Ctrl.clear();
    _s3Ctrl.clear();
    _showAdv = true;
    _showInst = true;
    _showFin = true;
    widget.onChanged(null, null, true, true, true);
    setState(() {});
  }

  Widget _buildStageCol(String label, String hint, TextEditingController ctrl, bool isOn, Color color, Color bgColor, Color borderCol, ValueChanged<String> onChanged, ValueChanged<bool> onToggle) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: isOn ? color : Colors.grey.shade600, fontWeight: FontWeight.w800, fontSize: 9.5))),
              const SizedBox(width: 2),
              SizedBox(height: 18, width: 28, child: Transform.scale(scale: 0.55, child: Switch.adaptive(value: isOn, activeTrackColor: color, onChanged: onToggle))),
            ],
          ),
          const SizedBox(height: 2),
          Opacity(
            opacity: isOn ? 1.0 : 0.4,
            child: TextField(
              controller: ctrl,
              enabled: isOn,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: onChanged,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: '₹ ',
                prefixStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 10.5),
                filled: true,
                fillColor: isOn ? bgColor : Colors.grey.shade200,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: borderCol)),
                disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: color, width: 1.5)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = PdfAdvanceStageData.compute(grandTotal: widget.payableTotal, totalPaidAmount: 0, remainingTotal: widget.payableTotal, customAdvanceAmount: widget.stage1Amount, customInstallAmount: widget.stage2Amount);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border.withValues(alpha: 0.25))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: Text('Custom Payment Stages (₹)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: AppColors.border))),
              TextButton(onPressed: _reset, style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: const Text('Reset (55% / 30% / 15%)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800))),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildStageCol('1. Adv (${d.advancePercentLabel})', d.auto55Amt.toStringAsFixed(0), _s1Ctrl, _showAdv, Colors.amber.shade900, Colors.amber.shade50, Colors.amber.shade700, _onBox1Changed, (v) { _showAdv = v; _notify(); setState(() {}); }),
              const SizedBox(width: 4),
              _buildStageCol('2. Inst (${d.installPercentLabel})', d.installationStageAmt.toStringAsFixed(0), _s2Ctrl, _showInst, Colors.teal.shade800, Colors.teal.shade50, Colors.teal.shade600, _onBox2Changed, (v) { _showInst = v; _notify(); setState(() {}); }),
              const SizedBox(width: 4),
              _buildStageCol('3. Fin (${d.finalPercentLabel})', d.finalStageAmt.toStringAsFixed(0), _s3Ctrl, _showFin, Colors.indigo.shade800, Colors.indigo.shade50, Colors.indigo.shade600, _onBox3Changed, (v) { _showFin = v; _notify(); setState(() {}); }),
            ],
          ),
        ],
      ),
    );
  }
}
