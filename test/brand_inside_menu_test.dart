import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/providers/language_provider.dart';
import 'package:pcm_wayanad/screens/calculator/brands/custom_brand_menu_helper.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/screens/calculator/widgets/calculator_inputs_widget.dart';
import 'package:pcm_wayanad/screens/calculator/widgets/quick_add/multi_rate_card_widget.dart';
import 'package:pcm_wayanad/services/brand_service.dart';

void main() {
  testWidgets('Web/Desktop shows + Add Brand inside BRAND SELECTION & CHANNEL SELECTION menus (no outside button) and hides on Android', (tester) async {
    SharedPreferences.setMockInitialValues({});
    BrandService.instance.customBoardBrands.clear();
    BrandService.instance.customChannelBrands.clear();
    CustomBrandMenuHelper.debugForceWebDesktop = true;
    addTearDown(() => CustomBrandMenuHelper.debugForceWebDesktop = null);

    final ctrl = CalculatorController();
    final lang = LanguageProvider();
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CalculatorInputsWidget(ctrl: ctrl, lang: lang, onStateChanged: () {}),
        ),
      ),
    ));
    expect(find.text('+ Add Brand'), findsNothing);
    expect(find.text('BRAND SELECTION'), findsOneWidget);
    expect(find.text('CHANNEL SELECTION (ചാനൽ)'), findsOneWidget);

    final brandTap = find.text(ctrl.selectedBrand ?? 'Select Brand').first;
    await tester.ensureVisible(brandTap);
    await tester.tap(brandTap);
    await tester.pumpAndSettle();
    expect(find.textContaining('+ Add Brand (Custom Board)'), findsOneWidget);
    await tester.tap(find.textContaining('+ Add Brand (Custom Board)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Elephant Board');
    await tester.tap(find.text('ADD BRAND'));
    await tester.pumpAndSettle();
    expect(BrandService.instance.customBoardBrands, contains('Elephant Board'));
    expect(ctrl.selectedBrand, equals('Elephant Board'));

    final channelTap = find.text(ctrl.selectedChannel ?? 'Select Channel').first;
    await tester.ensureVisible(channelTap);
    await tester.tap(channelTap);
    await tester.pumpAndSettle();
    expect(find.textContaining('+ Add Brand (Custom Channel)'), findsOneWidget);
    await tester.tap(find.textContaining('+ Add Brand (Custom Channel)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'JSW Channel');
    await tester.tap(find.text('ADD BRAND'));
    await tester.pumpAndSettle();
    expect(BrandService.instance.customChannelBrands, contains('JSW Channel'));
    expect(ctrl.selectedChannel, equals('JSW Channel'));

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MultiRateCardWidget(
          cardTitle: 'BASE TIER',
          initialRate: 70,
          totalAmount: 10000,
          isSelectedForPdf: true,
          availableBoards: const ['Gyproc'],
          availableChannels: const ['Gyproc'],
          onRateChanged: (_) {},
          onSetActiveTier: () {},
          onTogglePdfInclusion: (_) {},
          onBoardChanged: (_) {},
          onChannelChanged: (_) {},
        ),
      ),
    ));
    await tester.tap(find.text('Gyproc').first);
    await tester.pumpAndSettle();
    expect(find.text('+ Add Brand'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Android hides inside-menu + Add Brand option', (tester) async {
    SharedPreferences.setMockInitialValues({});
    CustomBrandMenuHelper.debugForceWebDesktop = false;
    addTearDown(() => CustomBrandMenuHelper.debugForceWebDesktop = null);

    final ctrl = CalculatorController();
    final lang = LanguageProvider();
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: CalculatorInputsWidget(ctrl: ctrl, lang: lang, onStateChanged: () {}))),
    ));
    final brandTap = find.text(ctrl.selectedBrand ?? 'Select Brand').first;
    await tester.ensureVisible(brandTap);
    await tester.tap(brandTap);
    await tester.pumpAndSettle();
    expect(find.textContaining('+ Add Brand'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
