import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/three_stage_payment_calculator.dart';

class PaymentTermsThreeStageCard extends StatelessWidget {
  final double quotationTotal;
  final double totalPaid;
  final VoidCallback? onPayActiveTap;

  const PaymentTermsThreeStageCard({super.key, required this.quotationTotal, required this.totalPaid, this.onPayActiveTap});

  Widget _stageBox(PaymentStageEntry s, ThreeStagePaymentPlan plan) {
    final status = plan.quotationTotal <= 0
        ? 'Pending (0%)'
        : (s.isComplete ? 'Stage Fully Paid' : (s.isLocked ? 'Locked until Stage ${s.stageNumber - 1} is paid' : (s.paidAmount <= 0 ? 'Not Started (0%)' : 'Paid so far: ₹${s.paidAmount.toStringAsFixed(2)}')));
    final fg = s.isComplete ? AppColors.resultGreen : (s.isLocked ? Colors.black45 : AppColors.border);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: s.isComplete ? const Color(0xFFECFDF5) : (s.isActive ? const Color(0xFFFFFBEB) : Colors.grey.shade50),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(s.isComplete ? Icons.check_circle_rounded : (s.isLocked ? Icons.lock_outline_rounded : Icons.pending_actions_rounded), size: 15, color: fg),
          const SizedBox(width: 6),
          Expanded(child: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: fg))),
          const SizedBox(width: 6),
          Text('₹${s.targetAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: fg)),
        ]),
        const SizedBox(height: 5),
        LinearProgressIndicator(value: s.progress, minHeight: 5, backgroundColor: Colors.grey.shade300, color: s.isComplete ? AppColors.resultGreen : AppColors.border),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(status, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg))),
          Text('${s.percent}%', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Colors.black87)),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = ThreeStagePaymentPlan.compute(quotationTotal: quotationTotal, totalPaid: totalPaid);
    final badgeBg = plan.isAllPaid ? const Color(0xFFDCFCE7) : Colors.amber.shade100;
    final badgeFg = plan.isAllPaid ? const Color(0xFF166534) : AppColors.border;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border.withValues(alpha: 0.22))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Wrap(spacing: 6, runSpacing: 4, alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
          const Text('Payment Terms & 3-Stage Installments', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: AppColors.border)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)), child: Text(plan.badgeText, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: badgeFg))),
        ]),
        const SizedBox(height: 3),
        Text('Quotation Total: ₹${plan.quotationTotal.toStringAsFixed(2)} • Total Paid: ₹${plan.totalPaid.toStringAsFixed(2)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Colors.black87, fontWeight: FontWeight.w600)),
        ...plan.stages.map((s) => _stageBox(s, plan)),
        if (onPayActiveTap != null && plan.activeShortfall > 0) ...[
          const SizedBox(height: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
            onPressed: onPayActiveTap,
            icon: const Icon(Icons.payment_rounded, size: 16),
            label: Text('Pay Active Installment (₹${plan.activeShortfall.toStringAsFixed(0)}) via Cashfree', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),
        ],
      ]),
    );
  }
}
