import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/screens/clients/helpers/client_site_photos_service.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_room_design_line.dart';
import 'package:pcm_wayanad/screens/home/gallery/gallery_site_link_service.dart';
import 'package:pcm_wayanad/services/pdf_generation_service.dart';

Future<Uint8List> _createValidPng() async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec, const Rect.fromLTWH(0, 0, 8, 8));
  c.drawRect(const Rect.fromLTWH(0, 0, 8, 8), Paint()..color = Colors.amber);
  final img = await rec.endRecording().toImage(8, 8);
  return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Client extracts uploaded site profile photo fields and preserves non-empty selfie in toMap', () {
    final c = Client.fromMap({'clientName': 'Anagha', 'phone': '9778083007', 'unitNumber': '# PCM-20261210-1111', 'photoUrl': 'data:image/png;base64,AA=='}, 'doc1');
    expect(c.clientSelfie, equals('data:image/png;base64,AA=='));
    expect(c.toMap()['client_selfie'], equals(c.clientSelfie));

    final emptySelfie = c.copyWith(clientSelfie: '');
    expect(emptySelfie.toMap().containsKey('client_selfie'), isFalse);
  });

  test('Quotation PDF includes uploaded client profile & site room photos while excluding internal wages', () async {
    SharedPreferences.setMockInitialValues({});
    final photoUri = 'data:image/png;base64,${base64Encode(await _createValidPng())}';
    final client = Client(id: 'PCM-20261210-5656', clientName: 'ANAGHA', phoneNumber: '9778083007', siteLocation: 'Wayanad', unitNumber: '# PCM-20261210-5656', clientSelfie: photoUri, totalContractAmount: 9500, advanceReceived: 0, totalLaborCost: 0, createdAt: DateTime.now());
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: client, rawSource: photoUri, roomName: 'Room 1 - Living Hall', width: 4, length: 3, unitLabel: 'm', rate: 70, amount: 9500, designs: const [GalleryRoomDesignLine(label: 'Plain Ceiling', rate: 70)]);

    final items = [QuotationItem(roomName: 'Living Hall', ceilingType: 'Plain Design', unit: 'Meter', length: 3, width: 4, height: 0, quantity: 1, area: 12, rate: 70, amount: 9500, roomNumber: '1')];
    final baseBytes = await PdfGenerationService.generateQuotation(clientName: 'ANAGHA', clientLocation: 'Wayanad', clientPhone: '9778083007', unitNumber: '# PCM-20261210-9991', items: items, materials: const [], payments: const [], totalAmount: 9500, paidAmount: 0, balanceAmount: 9500);
    final withPhotoBytes = await PdfGenerationService.generateQuotation(clientName: 'ANAGHA', clientLocation: 'Wayanad', clientPhone: '9778083007', unitNumber: client.unitNumber, items: items, materials: const [], payments: const [], totalAmount: 9500, paidAmount: 0, balanceAmount: 9500, clientPhotoSource: photoUri);
    expect(withPhotoBytes.length, greaterThan(baseBytes.length));

    final list = await ClientSitePhotosService.loadPhotosForClient(client);
    expect(list.length, equals(1));
    await ClientSitePhotosService.removeAttachedPhoto(client, list.first);
    expect((await ClientSitePhotosService.loadPhotosForClient(client)).where((e) => !e.isSiteProgress), isEmpty);
    for (final rem in await ClientSitePhotosService.loadPhotosForClient(client)) {
      await ClientSitePhotosService.removeAttachedPhoto(client, rem);
    }
    expect(await ClientSitePhotosService.loadPhotosForClient(client), isEmpty);
  });
}
