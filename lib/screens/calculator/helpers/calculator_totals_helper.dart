import '../calculator_controller.dart';
import '../../../models/quotation.dart';
import '../../../utils/calculator_utils.dart';

class CalculatorTotalsHelper {
  static void updateProjectTotals(CalculatorController ctrl) {
    final visibleItems = ctrl.currentItems.where((it) => !it.isHidden).toList();

    if (visibleItems.isEmpty) {
      ctrl.projectTotalAmount = 0.0;
      ctrl.projectDiscountAmount = 0.0;
      ctrl.projectTotalAreaSqFt = 0.0;
      final double advanceAmt = ctrl.currentPayments.fold(0.0, (sum, item) => sum + item.amount);
      ctrl.balanceAmount = 0.0 - advanceAmt;
      ctrl.notifyUI();
      return;
    }

    double subtotal = 0.0;
    double totalAreaSqFt = 0.0;

    for (var item in visibleItems) {
      double normalizedArea = CalculatorUtils.getNormalizedAreaSqFt(item);
      final double itemAmt = item.amount > 0 ? item.amount : (normalizedArea * item.rate);
      subtotal += itemAmt;
      totalAreaSqFt += normalizedArea;
    }

    double total = subtotal;

    if (ctrl.includeWastage) {
      total = total * 1.05;
      totalAreaSqFt = totalAreaSqFt * 1.05;
    }

    final discountPercent = ctrl.discountPercent;
    final discountAmt = (discountPercent > 0) ? (total * (discountPercent / 100.0)) : 0.0;
    final finalBaseTotal = total - discountAmt;

    // Optional Handwritten Final / Adjusted Amount Override (applies ONLY when user explicitly typed a manual amount)
    final double manualOverride = double.tryParse(ctrl.manualAmountController.text.trim()) ?? 0.0;
    final bool isExplicitManual = ctrl.isAdjustedAmountManual && manualOverride > 0 && (manualOverride - finalBaseTotal).abs() > 0.01;
    final double effectiveTotal = isExplicitManual ? manualOverride : finalBaseTotal;

    final double advanceAmt = ctrl.currentPayments.fold(0.0, (sum, item) => sum + item.amount);

    ctrl.projectTotalAmount = effectiveTotal;
    ctrl.projectDiscountAmount = discountAmt;
    ctrl.projectTotalAreaSqFt = totalAreaSqFt;
    ctrl.balanceAmount = effectiveTotal - advanceAmt;
    ctrl.notifyUI();
  }

  static void addPayment(CalculatorController ctrl, PaymentRecord payment) {
    ctrl.currentPayments.add(payment);
    updateProjectTotals(ctrl);
    ctrl.triggerAutoSave();
    ctrl.notifyUI();
  }

  static void deleteQuotationItem(CalculatorController ctrl, int index) {
    if (index >= 0 && index < ctrl.currentItems.length) {
      ctrl.currentItems.removeAt(index);
      updateProjectTotals(ctrl);
      ctrl.triggerAutoSave();
      ctrl.notifyUI();
    }
  }
}
