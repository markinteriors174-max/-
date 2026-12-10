import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/services/site_folder_merge_helper.dart';
import 'package:pcm_wayanad/services/web_quotation_cache_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SiteFolderMergeHelper merges live financials and caches locally', () async {
    SharedPreferences.setMockInitialValues({});
    final merged = <String, Client>{};

    final draftReg = Client(
      id: 'PCM-1001',
      clientName: 'PCM SITE',
      phoneNumber: '9383406185',
      siteLocation: '',
      unitNumber: '# PCM-20261210-0001',
      clientSelfie: '',
      totalContractAmount: 0.0,
      advanceReceived: 0.0,
      totalLaborCost: 0.0,
      createdAt: DateTime(2026, 12, 10),
    );
    final quote = Client(
      id: 'PCM-1001',
      clientName: 'Akhil T, V',
      phoneNumber: '+91 9383406185',
      siteLocation: 'Kalpetta, Wayanad',
      unitNumber: '# PCM-1001',
      clientSelfie: '',
      totalContractAmount: 14000.0,
      advanceReceived: 5000.0,
      totalLaborCost: 0.0,
      createdAt: DateTime(2026, 12, 10),
    );

    SiteFolderMergeHelper.mergeClient(merged, draftReg, draftReg.id);
    SiteFolderMergeHelper.mergeClient(merged, quote, quote.id, preferFinancial: true);

    expect(merged.length, equals(1));
    final result = merged.values.first;
    expect(result.clientName, equals('Akhil T, V'));
    expect(result.siteLocation, equals('Kalpetta, Wayanad'));
    expect(result.unitNumber, equals('# PCM-1001'));
    expect(result.totalContractAmount, equals(14000.0));
    expect(result.advanceReceived, equals(5000.0));

    await SiteFolderMergeHelper.saveCachedClients(merged.values.toList());
    final restored = await SiteFolderMergeHelper.loadCachedClients();
    expect(restored.length, equals(1));
    expect(restored.first.clientName, equals('Akhil T, V'));
    expect(restored.first.totalContractAmount, equals(14000.0));
  });

  test('WebQuotationCacheHelper persists and removes quotations in SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final quotation = Quotation(
      unitNumber: '# PCM-2002',
      clientName: 'Ramesh',
      clientPhone: '9876543210',
      clientLocation: 'Sulthan Bathery',
      date: '10-12-2026',
      totalAmount: 14000.0,
      paidAmount: 0.0,
      balanceAmount: 14000.0,
      manualAmount: 14000.0,
      items: [
        QuotationItem(
          roomName: 'Living Room',
          ceilingType: 'Gypsum Board',
          unit: 'Meter',
          length: 4,
          width: 3,
          height: 0,
          quantity: 1,
          area: 12.0,
          rate: 105.0,
          amount: 16386.55,
        ),
      ],
    );

    await WebQuotationCacheHelper.upsert(quotation);
    final loaded = await WebQuotationCacheHelper.loadAll();
    expect(loaded.length, equals(1));
    expect(loaded.first.items.length, equals(1));
    expect(loaded.first.manualAmount, equals(14000.0));

    await WebQuotationCacheHelper.removeByUnit('# PCM-2002');
    final afterDelete = await WebQuotationCacheHelper.loadAll();
    expect(afterDelete, isEmpty);
  });
}
