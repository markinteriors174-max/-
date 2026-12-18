import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/clients/widgets/action_buttons/action_button_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ActionButtonItem renders speaker icon and responds to tap', (tester) async {
    bool mainTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ActionButtonItem(
            icon: Icons.calculate,
            label: 'OPEN CALCULATOR',
            voiceDesc: 'സൈറ്റിന്റെ അളവുകളും ക്വട്ടേഷനും കണക്കാക്കാൻ.',
            onTap: () {
              mainTapped = true;
            },
            bgColor: Colors.red,
            textColor: Colors.white,
          ),
        ),
      ),
    );

    expect(find.text('OPEN CALCULATOR'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

    // Tap main button
    await tester.tap(find.text('OPEN CALCULATOR'));
    expect(mainTapped, isTrue);

    // Tap speaker icon button
    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await tester.pump();
  });
}
