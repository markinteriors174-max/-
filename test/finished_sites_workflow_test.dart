import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/models/client_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Finished Sites workflow maintains strict separation and restore capability', () {
    final activeSite = Quotation(
      id: 1,
      unitNumber: '# PCM-1',
      clientName: 'Active Client',
      clientPhone: '9876543210',
      clientLocation: 'Wayanad',
      date: '2025-01-01',
      totalAmount: 10000,
      paidAmount: 2000,
      balanceAmount: 8000,
      items: const [],
      isFinished: false,
    );

    final finishedSite = Quotation(
      id: 2,
      unitNumber: '# PCM-2',
      clientName: 'Finished Client',
      clientPhone: '9876543211',
      clientLocation: 'Kalpetta',
      date: '2025-01-01',
      totalAmount: 15000,
      paidAmount: 15000,
      balanceAmount: 0,
      items: const [],
      isFinished: true,
      finishedAt: DateTime.now(),
    );

    final allQuotations = [activeSite, finishedSite];

    // Active SITE FOLDERS filter: !q.isFinished && !q.isDeleted
    final activeFolders = allQuotations.where((q) => !q.isFinished && !q.isDeleted).toList();
    expect(activeFolders.length, 1);
    expect(activeFolders.first.clientName, 'Active Client');

    // FINISHED SITES filter: q.isFinished && !q.isDeleted
    final finishedFolders = allQuotations.where((q) => q.isFinished && !q.isDeleted).toList();
    expect(finishedFolders.length, 1);
    expect(finishedFolders.first.clientName, 'Finished Client');

    // Restore Finished Site to Active
    final restoredSite = finishedSite.copyWith(isFinished: false);
    expect(restoredSite.isFinished, isFalse);

    final updatedAll = [activeSite, restoredSite];
    final updatedActiveFolders = updatedAll.where((q) => !q.isFinished && !q.isDeleted).toList();
    expect(updatedActiveFolders.length, 2);
  });

  test('Client model parses correctly and provides clean summary fields for CompactClientCardWidget', () {
    final client = Client(
      id: 'client_101',
      clientName: 'Salim Santhosh',
      phoneNumber: '9847123456',
      siteLocation: 'Bathery',
      unitNumber: '# PCM-7',
      clientSelfie: '',
      totalContractAmount: 45000,
      advanceReceived: 15000,
      totalLaborCost: 8000,
      createdAt: DateTime.now(),
      status: 'Boarding',
    );

    expect(client.balanceDue, 30000);
    expect(client.clientName, 'Salim Santhosh');
    expect(client.unitNumber, '# PCM-7');
    expect(client.isFinished, isFalse);
  });
}
