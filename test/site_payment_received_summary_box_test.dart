import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/clients/widgets/action_buttons/site_payment_received_summary_box.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SitePaymentReceivedSummaryBox renders with speaker icon and payment log button', (tester) async {
    bool logTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SitePaymentReceivedSummaryBox(
            lastPaidAmount: 15000,
            totalPaid: 15000,
            balanceDue: 20000,
            onOpenPaymentLog: () {
              logTapped = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('GPay / Payment Received'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.text('PAYMENT LOG'), findsOneWidget);

    await tester.tap(find.text('PAYMENT LOG'));
    expect(logTapped, isTrue);

    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await tester.pump();
  });
}
