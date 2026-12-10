import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/calculator/pdf_preview_screen.dart';
import 'package:pcm_wayanad/screens/calculator/widgets/safe_pdf_preview_box.dart';
import 'package:pcm_wayanad/services/client_service.dart';
import 'package:pcm_wayanad/services/customer_sync_service.dart';
import 'package:pcm_wayanad/services/offline_firestore_guard.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_asset_cache_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_image_helper.dart';
import 'package:pcm_wayanad/widgets/brand_logo_overlay_widget.dart';
import 'package:pcm_wayanad/widgets/custom_app_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PdfAssetCacheHelper safely resolves seal.png and skips missing paths without crashing', () async {
    PdfAssetCacheHelper.clearCacheForTesting();
    final seal = await PdfAssetCacheHelper.loadMemoryImage('assets/images/seal.png', 'assets/images/official_seal.jpg');
    expect(seal, isNotNull);
    final rootSeal = await PdfAssetCacheHelper.loadMemoryImage('assets/seal.png');
    expect(rootSeal, isNotNull);
    final missing = await PdfAssetCacheHelper.loadMemoryImage('assets/images/does_not_exist.png');
    expect(missing, isNull);
  });

  test('PdfImageHelper caches LoadedFonts and OfflineFirestoreGuard activates cooldown on transport errors', () async {
    final f1 = await PdfImageHelper.loadFonts();
    final f2 = await PdfImageHelper.loadFonts();
    expect(identical(f1, f2), isTrue);

    expect(OfflineFirestoreGuard.shouldAttemptCloud(), isTrue);
    OfflineFirestoreGuard.recordError('test', Exception('WebChannelConnection unavailable'));
    expect(OfflineFirestoreGuard.shouldAttemptCloud(), isFalse);
    expect(await CustomerSyncService.instance.getCustomFieldFromCloud('PCM-1', 'shopDebts'), isNull);
    expect(await ClientService.instance.fetchTotalLaborCost('PCM-1'), equals(0.0));
    OfflineFirestoreGuard.recordSuccess();
    expect(OfflineFirestoreGuard.shouldAttemptCloud(), isTrue);
  });

  testWidgets('SafePdfPreviewBox invokes asyncBuilder only once across rebuilds with 0px overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    int calls = 0;
    Future<Uint8List> buildOnce() async {
      calls++;
      return Uint8List.fromList([0x25, 0x50, 0x44, 0x46]); // %PDF stub
    }

    await tester.pumpWidget(MaterialApp(
      home: PdfPreviewScreen(asyncBuilder: buildOnce, fileName: 'test.pdf'),
    ));
    await tester.pumpWidget(MaterialApp(
      home: PdfPreviewScreen(asyncBuilder: buildOnce, fileName: 'test.pdf'),
    ));
    expect(calls, equals(1));
    expect(find.byType(SafePdfPreviewBox), findsOneWidget);
  });

  testWidgets('CustomAppBar and BrandLogoOverlayWidget render cleanly with errorBuilder', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        appBar: CustomAppBar(title: 'PCM TEST'),
        body: BrandLogoOverlayWidget(child: SizedBox(width: 120, height: 80)),
      ),
    ));
    expect(find.text('PCM WAYANAD'), findsOneWidget);
  });
}
