import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_profile_portal_service.dart';
import 'package:pcm_wayanad/services/client_deduplication_helper.dart';
import 'package:pcm_wayanad/services/site_folder_merge_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Deduplicates Anagha ₹15,822.95 + blank ₹0.00 ghost and prevents duplicate phone creation on save', () async {
    SharedPreferences.setMockInitialValues({});
    final rich = Client(id: 'PCM-959781593', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Padinjarathara', unitNumber: '# PCM-959781593', clientSelfie: '', totalContractAmount: 15822.95, advanceReceived: 5000, totalLaborCost: 0, createdAt: DateTime(2026, 12, 10));
    final ghostSamePhone = Client(id: 'PCM-177581000', clientName: 'ANAGHA', phoneNumber: '+91 9778083007', siteLocation: 'Padinjarathara', unitNumber: '# PCM-177581000', clientSelfie: '', totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime(2026, 12, 11));
    final ghostNoPhone = Client(id: 'google_anagha', clientName: 'ANAGHA', phoneNumber: '', siteLocation: 'Padinjarathara', unitNumber: '# PCM-GOOGLE_ANAGHA', clientSelfie: 'data:image/png;base64,abc', totalContractAmount: 0, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime(2026, 12, 11));
    final distinctClient = Client(id: 'PCM-2002', clientName: 'ANAGHA', phoneNumber: '9847000099', siteLocation: 'Kalpetta', unitNumber: '# PCM-2002', clientSelfie: '', totalContractAmount: 9000, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime(2026, 12, 11));

    final merged = ClientDeduplicationHelper.consolidate([ghostSamePhone, ghostNoPhone, rich, distinctClient]);
    expect(merged.length, equals(2));
    final anagha = merged.firstWhere((c) => ClientDeduplicationHelper.digits10(c.phoneNumber) == '9778083007');
    expect(anagha.totalContractAmount, equals(15822.95));
    expect(anagha.advanceReceived, equals(5000));
    expect(anagha.clientSelfie, equals('data:image/png;base64,abc'));

    await SiteFolderMergeHelper.saveCachedClients(merged, cleanCloud: false);
    final updated = await ClientProfilePortalService.saveOrUpdateProfile(name: 'ANAGHA', phone: '9778083007', location: 'Padinjarathara');
    expect(updated.id, equals('PCM-959781593'));
    expect(updated.totalAmount, equals(15822.95));
    final cachedAfter = await SiteFolderMergeHelper.loadCachedClients();
    expect(cachedAfter.where((c) => c.clientName == 'ANAGHA').length, equals(2));
  });
}
