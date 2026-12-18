import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CalculatorController leaves manualAmountController strictly empty by default', () {
    final ctrl = CalculatorController();
    expect(ctrl.manualAmountController.text, equals(''));
    expect(ctrl.isAdjustedAmountManual, isFalse);

    // Populate from a quotation where manualAmount matches totalAmount or isManualOverride is false
    final qUnadjusted = Quotation(
      unitNumber: 'PCM-1001',
      clientName: 'Test Customer',
      clientPhone: '9876543210',
      clientLocation: 'Wayanad',
      date: '01-01-2026',
      totalAmount: 48887.39,
      paidAmount: 0,
      balanceAmount: 48887.39,
      manualAmount: 48887.39,
      isManualOverride: false,
      items: const [],
    );

    ctrl.loadQuotationState(qUnadjusted, force: true);
    expect(ctrl.manualAmountController.text, equals(''));
    expect(ctrl.isAdjustedAmountManual, isFalse);

    // Populate from a quotation where user explicitly entered a manual override (isManualOverride = true)
    final qAdjusted = Quotation(
      unitNumber: 'PCM-1002',
      clientName: 'Adjusted Customer',
      clientPhone: '9876543210',
      clientLocation: 'Wayanad',
      date: '01-01-2026',
      totalAmount: 48887.39,
      paidAmount: 0,
      balanceAmount: 45000.0,
      manualAmount: 45000.0,
      isManualOverride: true,
      items: const [],
    );

    ctrl.loadQuotationState(qAdjusted, force: true);
    expect(ctrl.manualAmountController.text, equals('45000.00'));
    expect(ctrl.isAdjustedAmountManual, isTrue);

    // Clear controller
    ctrl.manualAmountController.clear();
    ctrl.isAdjustedAmountManual = false;
    expect(ctrl.manualAmountController.text, equals(''));
    expect(ctrl.isAdjustedAmountManual, isFalse);
  });
}
