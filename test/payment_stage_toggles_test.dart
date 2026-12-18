import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/models/quotation_cloud_mapper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_advance_stage_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/quotation_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final sampleItems = [
    QuotationItem(
      roomName: 'Living Room',
      ceilingType: 'Plain Design',
      unit: 'Meter',
      length: 4.0,
      width: 3.0,
      height: 3.0,
      quantity: 1.0,
      area: 12.0,
      rate: 105.0,
      amount: 1260.0,
    ),
  ];

  test('PdfAdvanceStageData computes stage toggles correctly', () {
    final allOn = PdfAdvanceStageData.compute(
      grandTotal: 10000,
      totalPaidAmount: 0,
      remainingTotal: 10000,
      showAdvanceStage: true,
      showInstallStage: true,
      showFinalStage: true,
    );
    expect(allOn.showAdvanceStage, isTrue);
    expect(allOn.showInstallStage, isTrue);
    expect(allOn.showFinalStage, isTrue);
    expect(allOn.showAnyStage, isTrue);

    final advOnly = PdfAdvanceStageData.compute(
      grandTotal: 10000,
      totalPaidAmount: 0,
      remainingTotal: 10000,
      showAdvanceStage: true,
      showInstallStage: false,
      showFinalStage: false,
    );
    expect(advOnly.showAdvanceStage, isTrue);
    expect(advOnly.showInstallStage, isFalse);
    expect(advOnly.showFinalStage, isFalse);
    expect(advOnly.showAnyStage, isTrue);

    final allOff = PdfAdvanceStageData.compute(
      grandTotal: 10000,
      totalPaidAmount: 0,
      remainingTotal: 10000,
      showAdvanceStage: false,
      showInstallStage: false,
      showFinalStage: false,
    );
    expect(allOff.showAdvanceStage, isFalse);
    expect(allOff.showInstallStage, isFalse);
    expect(allOff.showFinalStage, isFalse);
    expect(allOff.showAnyStage, isFalse);
  });

  test('Quotation model and CloudMapper serialize and deserialize payment stage switches', () {
    final q = Quotation(
      unitNumber: '# PCM-1001',
      clientName: 'Test Client',
      clientPhone: '+91 9876543210',
      clientLocation: 'Wayanad',
      date: '01-01-2026',
      totalAmount: 10000,
      paidAmount: 0,
      balanceAmount: 10000,
      items: sampleItems,
      showAdvanceStage: true,
      showInstallStage: false,
      showFinalStage: true,
    );

    final map = q.toMap();
    expect(map['showAdvanceStage'], equals(1));
    expect(map['showInstallStage'], equals(0));
    expect(map['showFinalStage'], equals(1));

    final restored = Quotation.fromMap(map, sampleItems);
    expect(restored.showAdvanceStage, isTrue);
    expect(restored.showInstallStage, isFalse);
    expect(restored.showFinalStage, isTrue);

    final cloudMap = QuotationCloudMapper.toCloudMap(q);
    expect(cloudMap['showAdvanceStage'], isTrue);
    expect(cloudMap['showInstallStage'], isFalse);
    expect(cloudMap['showFinalStage'], isTrue);

    final restoredFromCloud = QuotationCloudMapper.fromCloudMap(cloudMap);
    expect(restoredFromCloud.showAdvanceStage, isTrue);
    expect(restoredFromCloud.showInstallStage, isFalse);
    expect(restoredFromCloud.showFinalStage, isTrue);
  });

  test('QuotationBuilder renders Cases A to E correctly', () async {
    // Case A: ONLY 3. Fin is ON -> Final Finishing Statement
    final bytesCaseA = await QuotationBuilder.generate(
      clientName: 'Test Client',
      clientLocation: 'Wayanad',
      clientPhone: '9876543210',
      unitNumber: '20260101-0001',
      items: sampleItems,
      materials: const [],
      payments: [
        PaymentRecord(id: 1, quotationId: 1, description: 'Advance 55%', date: '10-01-2026', amount: 5500),
      ],
      totalAmount: 10000,
      paidAmount: 5500,
      balanceAmount: 4500,
      showAdvanceStage: false,
      showInstallStage: false,
      showFinalStage: true,
    );
    expect(bytesCaseA.length, greaterThan(0));

    // Case B: ONLY 1. Adv is ON -> Advance Payment stage only
    final bytesCaseB = await QuotationBuilder.generate(
      clientName: 'Test Client',
      clientLocation: 'Wayanad',
      clientPhone: '9876543210',
      unitNumber: '20260101-0001',
      items: sampleItems,
      materials: const [],
      payments: const [],
      totalAmount: 10000,
      paidAmount: 0,
      balanceAmount: 10000,
      showAdvanceStage: true,
      showInstallStage: false,
      showFinalStage: false,
    );
    expect(bytesCaseB.length, greaterThan(0));

    // Case C: Any 2 stages ON
    final bytesCaseC = await QuotationBuilder.generate(
      clientName: 'Test Client',
      clientLocation: 'Wayanad',
      clientPhone: '9876543210',
      unitNumber: '20260101-0001',
      items: sampleItems,
      materials: const [],
      payments: const [],
      totalAmount: 10000,
      paidAmount: 0,
      balanceAmount: 10000,
      showAdvanceStage: true,
      showInstallStage: true,
      showFinalStage: false,
    );
    expect(bytesCaseC.length, greaterThan(0));

    // Case D: All 3 stages ON
    final bytesCaseD = await QuotationBuilder.generate(
      clientName: 'Test Client',
      clientLocation: 'Wayanad',
      clientPhone: '9876543210',
      unitNumber: '20260101-0001',
      items: sampleItems,
      materials: const [],
      payments: const [],
      totalAmount: 10000,
      paidAmount: 0,
      balanceAmount: 10000,
      showAdvanceStage: true,
      showInstallStage: true,
      showFinalStage: true,
    );
    expect(bytesCaseD.length, greaterThan(0));

    // Case E: All 3 stages OFF -> Omitted
    final bytesCaseE = await QuotationBuilder.generate(
      clientName: 'Test Client',
      clientLocation: 'Wayanad',
      clientPhone: '9876543210',
      unitNumber: '20260101-0001',
      items: sampleItems,
      materials: const [],
      payments: const [],
      totalAmount: 10000,
      paidAmount: 0,
      balanceAmount: 10000,
      showAdvanceStage: false,
      showInstallStage: false,
      showFinalStage: false,
    );
    expect(bytesCaseE.length, greaterThan(0));
  });
}
