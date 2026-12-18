import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/client_workspace_screen.dart';
import 'package:pcm_wayanad/screens/clients/widgets/compact_client_card_widget.dart';

void main() {
  testWidgets('CompactClientCardWidget displays trash icon on outer card and handles safe delete confirmation', (tester) async {
    final client = Client(
      id: 'client_101',
      clientName: 'Rahul Sharma',
      phoneNumber: '9876543210',
      siteLocation: 'Kalpetta',
      unitNumber: '# PCM-101',
      clientSelfie: '',
      totalContractAmount: 50000,
      advanceReceived: 10000,
      totalLaborCost: 5000,
      createdAt: DateTime.now(),
      status: 'In Progress',
    );

    bool cardTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompactClientCardWidget(
            client: client,
            onRefresh: () {},
            onTap: () {
              cardTapped = true;
            },
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Move this site folder to Trash?'), findsOneWidget);
    expect(cardTapped, isFalse);

    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    expect(find.text('Move this site folder to Trash?'), findsNothing);
    expect(cardTapped, isFalse);

    await tester.tap(find.text('RAHUL SHARMA'));
    await tester.pumpAndSettle();
    expect(cardTapped, isTrue);
  });

  testWidgets('ClientWorkspaceScreen does not contain duplicate delete trash button', (tester) async {
    final client = Client(
      id: 'client_102',
      clientName: 'Anitha Varma',
      phoneNumber: '9876543211',
      siteLocation: 'Mananthavady',
      unitNumber: '# PCM-102',
      clientSelfie: '',
      totalContractAmount: 60000,
      advanceReceived: 20000,
      totalLaborCost: 8000,
      createdAt: DateTime.now(),
      status: 'Planning',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ClientWorkspaceScreen(
          client: client,
          onRefresh: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });
}
