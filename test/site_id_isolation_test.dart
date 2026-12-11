import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/services/site_folder_merge_helper.dart';

void main() {
  test('Clients with distinct siteIds never leak photos, rooms, or totals even with same phone', () async {
    SharedPreferences.setMockInitialValues({});
    final anagha = Client(
      id: 'PCM-CLIENT_SESSION_959781593',
      clientName: 'Anagha',
      phoneNumber: '9778083007',
      siteLocation: 'Kalpetta',
      unitNumber: '# PCM-CLIENT_SESSION_959781593',
      clientSelfie: '',
      totalContractAmount: 15822.95,
      advanceReceived: 5000,
      totalLaborCost: 0,
      createdAt: DateTime(2026, 12, 10),
    );
    final madhu = Client(
      id: 'PCM-MADHU_NEW_1001',
      clientName: 'Madhu',
      phoneNumber: '9778083007',
      siteLocation: 'Sulthan Bathery',
      unitNumber: '# PCM-MADHU_NEW_1001',
      clientSelfie: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=',
      totalContractAmount: 0,
      advanceReceived: 0,
      totalLaborCost: 0,
      createdAt: DateTime(2026, 12, 11),
    );

    final merged = <String, Client>{};
    final anaghaGhost = anagha.copyWith(id: 'PCM-ANAGHA_GHOST_99', unitNumber: '# PCM-ANAGHA_GHOST_99', totalContractAmount: 0, advanceReceived: 0);
    SiteFolderMergeHelper.mergeClient(merged, anaghaGhost, anaghaGhost.id);
    SiteFolderMergeHelper.mergeClient(merged, anagha, anagha.id);
    SiteFolderMergeHelper.mergeClient(merged, madhu, madhu.id);
    expect(merged.length, equals(2));
    expect(merged.values.firstWhere((c) => c.clientName == 'Anagha').totalContractAmount, equals(15822.95));

    await GallerySiteLinkService.attachPhotoToSiteRoom(
      client: anagha,
      rawSource: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2Z0AAAAASUVORK5CYII=',
      roomName: 'Room 1 - Living Room',
      width: 4,
      length: 5,
      unitLabel: 'm',
      rate: 70,
      amount: 15822.95,
    );

    final anaghaPhotos = await ClientSitePhotosService.loadPhotosForClient(anagha);
    final madhuPhotos = await ClientSitePhotosService.loadPhotosForClient(madhu);
    expect(anaghaPhotos.length, equals(1));
    expect(madhuPhotos, isEmpty);
    expect(madhu.totalContractAmount, equals(0.0));
    expect(madhu.balanceDue, equals(0.0));
  });
}
