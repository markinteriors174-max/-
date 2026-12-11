import 'dart:math' as math;

class PaymentStageEntry {
  final int stageNumber;
  final String title;
  final double targetAmount, paidAmount, progress;
  final bool isComplete, isActive, isLocked;

  const PaymentStageEntry({
    required this.stageNumber,
    required this.title,
    required this.targetAmount,
    required this.paidAmount,
    required this.progress,
    required this.isComplete,
    required this.isActive,
    required this.isLocked,
  });

  int get percent => (progress * 100).round().clamp(0, 100);
}

class ThreeStagePaymentPlan {
  final double quotationTotal, totalPaid, remainingBalance, activeShortfall;
  final int activeStageNumber;
  final bool isAllPaid;
  final String activeStageTitle, badgeText;
  final List<PaymentStageEntry> stages;

  const ThreeStagePaymentPlan({
    required this.quotationTotal,
    required this.totalPaid,
    required this.remainingBalance,
    required this.activeShortfall,
    required this.activeStageNumber,
    required this.isAllPaid,
    required this.activeStageTitle,
    required this.badgeText,
    required this.stages,
  });

  static double _r2(double v) => (v * 100).round() / 100;

  factory ThreeStagePaymentPlan.compute({required double quotationTotal, required double totalPaid}) {
    final total = (quotationTotal.isFinite && quotationTotal > 0) ? _r2(quotationTotal) : 0.0;
    final paid = (totalPaid.isFinite && totalPaid > 0 && total > 0) ? _r2(totalPaid) : 0.0;
    final t1 = _r2(total * 0.55), t2 = _r2(total * 0.30), t3 = _r2(math.max(0.0, total - t1 - t2));
    final p1 = paid > 0 ? _r2(math.min(paid, t1)) : 0.0;
    final c1 = paid > 0 && t1 > 0 && p1 >= t1 - 0.01;
    final p2 = c1 ? _r2(math.min(math.max(0.0, paid - t1), t2)) : 0.0;
    final c2 = c1 && t2 > 0 && p2 >= t2 - 0.01;
    final p3 = c2 ? _r2(math.min(math.max(0.0, paid - t1 - t2), t3)) : 0.0;
    final c3 = c2 && t3 > 0 && p3 >= t3 - 0.01;
    final allPaid = total > 0 && paid > 0 && c1 && c2 && c3;

    final int active = allPaid ? 4 : (!c1 ? 1 : (!c2 ? 2 : 3));
    final double shortfall = total <= 0 ? 0.0 : (allPaid ? 0.0 : _r2(active == 1 ? math.max(0.0, t1 - p1) : (active == 2 ? math.max(0.0, t2 - p2) : math.max(0.0, t3 - p3))));
    final String badge = total <= 0 ? 'QUOTATION PENDING' : (allPaid ? '100% PAID' : (paid <= 0 ? '0% PAID • STAGE 1 PENDING' : 'Stage $active / 3 Active'));
    final String title = total <= 0 ? 'Quotation Pending' : (allPaid ? 'All Stages Fully Paid' : 'Stage $active / 3 Installment');

    double prog(double p, double t, bool comp) => (total <= 0 || paid <= 0 || t <= 0) ? 0.0 : (comp ? 1.0 : (p / t).clamp(0.0, 1.0));
    return ThreeStagePaymentPlan(
      quotationTotal: total, totalPaid: paid, remainingBalance: math.max(0.0, total - paid),
      activeShortfall: shortfall, activeStageNumber: active, isAllPaid: allPaid,
      activeStageTitle: title, badgeText: badge,
      stages: [
        PaymentStageEntry(stageNumber: 1, title: 'Stage 1: Advance Booking (55%)', targetAmount: t1, paidAmount: p1, progress: prog(p1, t1, c1), isComplete: c1, isActive: total > 0 && active == 1, isLocked: false),
        PaymentStageEntry(stageNumber: 2, title: 'Stage 2: Sheet & Framing Work (30%)', targetAmount: t2, paidAmount: p2, progress: c1 ? prog(p2, t2, c2) : 0.0, isComplete: c2, isActive: active == 2, isLocked: !c1),
        PaymentStageEntry(stageNumber: 3, title: 'Stage 3: Final Handover & Inspection (15%)', targetAmount: t3, paidAmount: p3, progress: c2 ? prog(p3, t3, c3) : 0.0, isComplete: c3, isActive: active == 3, isLocked: !c2),
      ],
    );
  }
}
