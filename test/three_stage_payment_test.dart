import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/utils/three_stage_payment_calculator.dart';
import 'package:pcm_wayanad/widgets/payment_terms_three_stage_card.dart';

void main() {
  test('Zero total or zero paid NEVER produces 100% PAID or Stage Fully Paid', () {
    final zeroBoth = ThreeStagePaymentPlan.compute(quotationTotal: 0, totalPaid: 0);
    expect(zeroBoth.isAllPaid, isFalse);
    expect(zeroBoth.badgeText, equals('QUOTATION PENDING'));
    expect(zeroBoth.stages.every((s) => !s.isComplete && s.percent == 0), isTrue);

    final zeroPaid = ThreeStagePaymentPlan.compute(quotationTotal: 100000, totalPaid: 0);
    expect(zeroPaid.isAllPaid, isFalse);
    expect(zeroPaid.badgeText, equals('0% PAID • STAGE 1 PENDING'));
    expect(zeroPaid.stages.every((s) => !s.isComplete && s.percent == 0), isTrue);

    final partial = ThreeStagePaymentPlan.compute(quotationTotal: 100000, totalPaid: 65000);
    expect(partial.stages[0].isComplete, isTrue);
    expect(partial.stages[0].percent, equals(100));
    expect(partial.stages[1].isComplete, isFalse);
    expect(partial.stages[1].paidAmount, equals(10000));
    expect(partial.stages[2].isLocked, isTrue);
    expect(partial.isAllPaid, isFalse);

    final full = ThreeStagePaymentPlan.compute(quotationTotal: 100000, totalPaid: 100000);
    expect(full.isAllPaid, isTrue);
    expect(full.badgeText, equals('100% PAID'));
    expect(full.stages.every((s) => s.isComplete && s.percent == 100), isTrue);
  });

  testWidgets('PaymentTermsThreeStageCard renders zero-paid & 300px viewport with 0px overflow', (tester) async {
    tester.view.physicalSize = const Size(300, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: PaymentTermsThreeStageCard(quotationTotal: 0, totalPaid: 0)))));
    expect(tester.takeException(), isNull);
    expect(find.text('100% PAID'), findsNothing);
    expect(find.text('Stage Fully Paid'), findsNothing);
    expect(find.text('QUOTATION PENDING'), findsOneWidget);
    expect(find.text('0%'), findsNWidgets(3));
  });
}
