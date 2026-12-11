import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/calculator/widgets/advance_stage_editor_bar.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_advance_stage_helper.dart';

void main() {
  test('PdfAdvanceStageData auto-calculates 55% and preserves exact custom higher advance amount', () {
    final auto = PdfAdvanceStageData.compute(grandTotal: 20000, totalPaidAmount: 0, remainingTotal: 20000);
    expect(auto.auto55Amt, equals(11000.0));
    expect(auto.effectiveAdvanceAmt, equals(11000.0));
    expect(auto.advancePercentLabel, equals('55%'));
    expect(auto.installationStageAmt, equals(6000.0));
    expect(auto.finalStageAmt, equals(3000.0));

    final custom = PdfAdvanceStageData.compute(grandTotal: 20000, totalPaidAmount: 0, remainingTotal: 20000, customAdvanceAmount: 15000);
    expect(custom.isCustomAdvance, isTrue);
    expect(custom.effectiveAdvanceAmt, equals(15000.0));
    expect(custom.advancePercentLabel, equals('75%'));
    expect(custom.effectiveAdvanceAmt + custom.installationStageAmt + custom.finalStageAmt, closeTo(20000.0, 0.02));
  });

  testWidgets('AdvanceStageEditorBar lets user enter custom advance and reset to 55% with 0px overflow', (tester) async {
    double? applied = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SizedBox(width: 320, child: AdvanceStageEditorBar(onApplyAdvance: (v) => applied = v))),
    ));
    await tester.enterText(find.byType(TextField), '15000');
    await tester.tap(find.text('APPLY'));
    await tester.pump();
    expect(applied, equals(15000.0));

    await tester.tap(find.text('55%'));
    await tester.pump();
    expect(applied, isNull);
    expect(tester.takeException(), isNull);
  });
}
