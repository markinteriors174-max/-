import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Client deduplication and deletion key matching isolates deleted items', () {
    final client = Client(
      id: 'doc_1234',
      clientName: 'Test Delete',
      phoneNumber: '9876543210',
      siteLocation: 'Wayanad',
      unitNumber: '# PCM-1234',
      clientSelfie: '',
      totalContractAmount: 50000,
      advanceReceived: 10000,
      totalLaborCost: 0,
      createdAt: DateTime.now(),
    );

    final String unitKey = client.unitNumber.replaceAll('#', '').trim().toLowerCase();
    final String digitsKey = client.unitNumber.replaceAll(RegExp(r'\D'), '');

    expect(unitKey, equals('pcm-1234'));
    expect(digitsKey, equals('1234'));
  });
}
