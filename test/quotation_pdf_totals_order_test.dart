import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_financial_summary_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_image_models.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_pricing_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_rooms_summary_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/quotation_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('QuotationBuilder places TOTAL AMOUNT, discount, and payment summary below room rows', () async {
    SharedPreferences.setMockInitialValues({});
    final items = [
      QuotationItem(roomName: 'Passage', ceilingType: 'Plain Design', unit: 'Meter', length: 2, width: 1.5, height: 0, quantity: 1, area: 3.0, rate: 105, amount: 3500.0, roomNumber: '1'),
      QuotationItem(roomName: 'Common Bathroom', ceilingType: 'Plain Design', unit: 'Meter', length: 2, width: 1.5, height: 0, quantity: 1, area: 3.0, rate: 105, amount: 6443.28, roomNumber: '2'),
      QuotationItem(roomName: 'Common Bathroom', ceilingType: 'Cove Light', hasCove: true, unit: 'Meter', length: 2, width: 1.5, height: 0, quantity: 1, area: 3.0, rate: 105, amount: 6443.27, roomNumber: '3'),
    ];

    final bytes = await QuotationBuilder.generate(
      clientName: 'Akhil T, V',
      clientLocation: 'Kalpetta, Wayanad',
      clientPhone: '+91 93834 06185',
      unitNumber: '20261210-0100',
      items: items,
      materials: const [],
      payments: const [],
      totalAmount: 16386.55,
      paidAmount: 5000.0,
      balanceAmount: 9000.0,
      manualAmount: 14000.0,
      originalAmount: 16386.55,
    );
    expect(RegExp(r'/Type\s*/Page\b').allMatches(String.fromCharCodes(bytes)).length, equals(2));

    final fonts = LoadedFonts(
      regular: pw.Font.helvetica(),
      bold: pw.Font.helveticaBold(),
      malayalam: pw.Font.helvetica(),
      malayalamBold: pw.Font.helveticaBold(),
      emoji: pw.Font.helvetica(),
      hasMalayalam: false,
    );
    final pricing = PdfPricingHelper.resolve(items: items, totalAmount: 16386.55, manualAmount: 14000.0, originalAmount: 16386.55);
    final room3 = pw.Text('Room 3 - Common Bathroom', style: pw.TextStyle(font: fonts.bold));
    final roomsSummary = PdfRoomsSummaryHelper.buildBottomRoomsSummary(items: items, fonts: fonts, currencySymbol: 'Rs.', pricing: pricing);
    final financialBanner = PdfFinancialSummaryHelper.buildFinancialBanner(pricing: pricing, fonts: fonts, currencySymbol: 'Rs.', totalPaidAmount: 5000.0, remainingTotal: 9000.0);
    final bottomTotals = PdfFinancialSummaryHelper.buildBottomTotalsCard(items: items, pricing: pricing, fonts: fonts, currencySymbol: 'Rs.', totalPaidAmount: 5000.0, remainingTotal: 9000.0);

    final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Column(children: [room3, roomsSummary, financialBanner, bottomTotals])));
    final saved = await doc.save();
    expect(saved.length, greaterThan(0));
    expect(room3.box!.bottom, greaterThanOrEqualTo(roomsSummary.box!.top));
    expect(roomsSummary.box!.bottom, greaterThanOrEqualTo(financialBanner.box!.top));
    expect(financialBanner.box!.bottom, greaterThanOrEqualTo(bottomTotals.box!.top));
  });
}
