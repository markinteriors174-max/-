import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_image_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_pricing_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_rooms_summary_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/pdf_text_helper.dart';
import 'package:pcm_wayanad/services/pdf_utils/quotation_builder.dart';
import 'package:pcm_wayanad/models/quotation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Generate PDF successfully', () async {
    SharedPreferences.setMockInitialValues({
      'bank_upi_id': '9383406185@ybl',
    });
    
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Plain Design',
        unit: 'Ft',
        length: 1.3,
        width: 3.2,
        height: 10,
        quantity: 1,
        area: 44.09,
        rate: 70,
        amount: 3086.25,
        colorPattern: 'Expert',
        brandName: 'Saint-Gobain Gyproc (Regular) + kj',
      ),
      QuotationItem(
        roomName: 'Main Living Hall',
        ceilingType: 'Center Design',
        unit: 'Ft',
        length: 3.6,
        width: 1.7,
        height: 10,
        quantity: 1,
        area: 66.24,
        rate: 70,
        amount: 4636.92,
        colorPattern: 'Expert',
        brandName: 'Saint-Gobain Gyproc (Regular) + kj',
        hasCentralDesign: true,
      ),
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Cove Light',
        unit: 'Ft',
        length: 2.4,
        width: 1.2,
        height: 10,
        quantity: 1,
        area: 32.04,
        rate: 70,
        amount: 2242.96,
        colorPattern: 'Warm White (3000K)',
        brandName: 'Saint-Gobain Gyproc (Regular) + k - kj - Standard Medium G.I. (0.45mm)',
        hasCove: true,
      ),
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Plain Design',
        unit: 'Ft',
        length: 2.4,
        width: 0.5,
        height: 10,
        quantity: 1,
        area: 278.42,
        rate: 70,
        amount: 19489.51,
        colorPattern: 'Warm White (3000K)',
        brandName: 'Saint-Gobain Gyproc (Regular) + k - kj - Standard Medium G.I. (0.45mm)',
      ),
    ];

    final bytes = await QuotationBuilder.generate(
      clientName: 'JOSEPH MATHEW',
      clientLocation: 'Pallikkunnu',
      clientPhone: '+91 94979076447',
      unitNumber: '20261117-1622',
      items: items,
      materials: [],
      payments: [],
      totalAmount: 29455.64,
      paidAmount: 0,
      balanceAmount: 29455.64,
    );

    expect(bytes, isNotNull);
    expect(bytes.length, greaterThan(0));

    final pdfStr = String.fromCharCodes(bytes);
    final pageMatches = RegExp(r'/Type\s*/Page\b').allMatches(pdfStr).length;
    debugPrint('Generated PDF Page count: $pageMatches');
    expect(pageMatches, equals(2));

    final file = File('test_output.pdf');
    try {
      await file.writeAsBytes(bytes);
      debugPrint('Saved PDF to: ${file.absolute.path}');
    } on FileSystemException catch (e) {
      debugPrint('Skipped writing test_output.pdf (locked by preview): $e');
    }
  });

  test('Generate PDF without digital signature', () async {
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Plain Design',
        unit: 'Ft',
        length: 1.3,
        width: 3.2,
        height: 10,
        quantity: 1,
        area: 44.09,
        rate: 70,
        amount: 3086.25,
      ),
    ];

    final bytesWithoutSig = await QuotationBuilder.generate(
      clientName: 'JOSEPH MATHEW',
      clientLocation: 'Pallikkunnu',
      clientPhone: '+91 94979076447',
      unitNumber: '20261117-1622',
      items: items,
      materials: [],
      payments: [],
      totalAmount: 3086.25,
      paidAmount: 0,
      balanceAmount: 3086.25,
      includeDigitalSignature: false,
    );

    expect(bytesWithoutSig, isNotNull);
    expect(bytesWithoutSig.length, greaterThan(0));
  });

  test('Generate PDF with payment breakdown and remaining amount', () async {
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Plain Design',
        unit: 'Ft',
        length: 10,
        width: 10,
        height: 10,
        quantity: 1,
        area: 100,
        rate: 100,
        amount: 10000.0,
      ),
    ];

    // Total 10000, Advance 55% = 5500 paid
    final payments = [
      PaymentRecord(
        id: 1,
        quotationId: 1,
        description: 'Advance 55%',
        date: '2026-11-17',
        amount: 5500.0,
      ),
    ];

    final bytesWithPayment = await QuotationBuilder.generate(
      clientName: 'JOSEPH MATHEW',
      clientLocation: 'Pallikkunnu',
      clientPhone: '+91 94979076447',
      unitNumber: '20261117-1622',
      items: items,
      materials: [],
      payments: payments,
      totalAmount: 10000.0,
      paidAmount: 5500.0,
      balanceAmount: 4500.0,
      includeDigitalSignature: true,
    );

    expect(bytesWithPayment, isNotNull);
    expect(bytesWithPayment.length, greaterThan(0));

    final pdfStr = String.fromCharCodes(bytesWithPayment);
    final pageMatches = RegExp(r'/Type\s*/Page\b').allMatches(pdfStr).length;
    expect(pageMatches, equals(2));
  });

  test('Generate PDF with multiple payments in PAYMENT HISTORY LOG', () async {
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Plain Design',
        unit: 'Ft',
        length: 10,
        width: 10,
        height: 10,
        quantity: 1,
        area: 100,
        rate: 100,
        amount: 10000.0,
      ),
    ];

    final payments = [
      PaymentRecord(
        id: 1,
        quotationId: 1,
        description: 'Advance Payment',
        date: '10-11-2026',
        amount: 5500.0,
      ),
      PaymentRecord(
        id: 2,
        quotationId: 1,
        description: 'Sheet Installation',
        date: '15-11-2026',
        amount: 3000.0,
      ),
    ];

    final bytes = await QuotationBuilder.generate(
      clientName: 'JOSEPH MATHEW',
      clientLocation: 'Pallikkunnu',
      clientPhone: '+91 94979076447',
      unitNumber: '20261117-1622',
      items: items,
      materials: [],
      payments: payments,
      totalAmount: 10000.0,
      paidAmount: 8500.0,
      balanceAmount: 1500.0,
      includeDigitalSignature: true,
    );

    expect(bytes, isNotNull);
    final pdfStr = String.fromCharCodes(bytes);
    final pageMatches = RegExp(r'/Type\s*/Page\b').allMatches(pdfStr).length;
    expect(pageMatches, equals(2));
  });

  test('Generate PDF with selected multi-tier estimates and verify 2-page constraint', () async {
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Plain Design',
        unit: 'Ft',
        length: 10,
        width: 10,
        height: 10,
        quantity: 1,
        area: 100,
        rate: 105,
        amount: 10500.0,
      ),
    ];

    final selectedTiers = [
      {'name': 'BASE TIER (₹105 / sq.ft)', 'rate': 105.0},
      {'name': 'PREMIUM TIER (₹120 / sq.ft)', 'rate': 120.0},
      {'name': 'LUXURY TIER (₹145 / sq.ft)', 'rate': 145.0},
    ];

    final bytes = await QuotationBuilder.generate(
      clientName: 'JOSEPH MATHEW',
      clientLocation: 'Pallikkunnu',
      clientPhone: '+91 94979076447',
      unitNumber: '20261117-1622',
      items: items,
      materials: [],
      payments: [],
      totalAmount: 10500.0,
      paidAmount: 0.0,
      balanceAmount: 10500.0,
      includeDigitalSignature: true,
      selectedTiersList: selectedTiers,
    );

    expect(bytes, isNotNull);
    expect(bytes.length, greaterThan(0));
    final pdfStr = String.fromCharCodes(bytes);
    final pageMatches = RegExp(r'/Type\s*/Page\b').allMatches(pdfStr).length;
    debugPrint('PDF with Selected Tiers Page count: $pageMatches');
    expect(pageMatches, equals(2));
  });

  test('PDF renders Malayalam Location without missing-glyph warnings and strips Malayalam from Anti-Rust spec', () async {
    final fonts = await PdfImageHelper.loadFonts();
    expect(fonts.hasMalayalam, isTrue);

    final cleanedAntiRust = PdfTextHelper.cleanEnglishSpec(
      'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      fallback: 'Rust-Proof — Heavy Galvanized Zinc Coating',
      fonts: fonts,
    );
    expect(cleanedAntiRust, equals('Rust-Proof — Heavy Galvanized Zinc Coating'));

    final List<String> missingGlyphLogs = [];
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Gypsum Board',
        unit: 'Meter',
        length: 3.0,
        width: 3.0,
        height: 3.0,
        quantity: 1,
        area: 96.88,
        rate: 105.0,
        amount: 10172.40,
      ),
    ];

    final bytes = await runZoned(
      () => QuotationBuilder.generate(
        clientName: 'Akhil T, V',
        clientLocation: 'കൽപ്പറ്റ, വയനാട്',
        clientPhone: '+91 93834 06185',
        unitNumber: '20261207-0001',
        items: items,
        materials: [],
        payments: [],
        totalAmount: 10172.40,
        paidAmount: 0.0,
        balanceAmount: 10172.40,
        channelAntiRustStatus: 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)',
      ),
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) {
          if (line.contains('Unable to find a font to draw')) {
            missingGlyphLogs.add(line);
          }
          parent.print(zone, line);
        },
      ),
    );

    expect(missingGlyphLogs, isEmpty);
    expect(bytes.length, greaterThan(0));
    final pdfStr = String.fromCharCodes(bytes);
    expect(pdfStr.contains('NotoSansMalayalam'), isTrue);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(pdfStr).length, equals(2));
  });

  test('PdfRoomsSummaryHelper counts Plain, Cove, Center designs and totals accurately', () async {
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Gypsum Board',
        designName: 'Plain Ceiling',
        unit: 'Meter',
        length: 4,
        width: 3,
        height: 0,
        quantity: 1,
        area: 12.0,
        rate: 105.0,
        amount: 13562.64,
      ),
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Gypsum Board',
        designName: 'Cove Light',
        hasCove: true,
        unit: 'Meter',
        length: 10,
        width: 0.5,
        height: 0,
        quantity: 1,
        area: 5.0,
        rate: 105.0,
        amount: 5651.10,
      ),
      QuotationItem(
        roomName: 'Bedroom',
        ceilingType: 'Gypsum Board',
        designName: 'Square Design',
        hasCentralDesign: true,
        unit: 'Meter',
        length: 2,
        width: 2,
        height: 0,
        quantity: 1,
        area: 4.0,
        rate: 105.0,
        amount: 4520.88,
      ),
      QuotationItem(
        roomName: 'Hall',
        ceilingType: 'Gypsum Board',
        designName: 'Round Design',
        hasCentralDesign: true,
        unit: 'Meter',
        length: 1.5,
        width: 1.5,
        height: 0,
        quantity: 1,
        area: 2.25,
        rate: 105.0,
        amount: 2543.00,
      ),
    ];

    final summary = PdfRoomsSummaryHelper.summarize(items);
    expect(summary.totalRooms, equals(4));
    expect(summary.plainCount, equals(1));
    expect(summary.coveCount, equals(1));
    expect(summary.centerCount, equals(2));
    expect(summary.totalAmount, closeTo(26277.62, 0.01));

    final bytes = await QuotationBuilder.generate(
      clientName: 'Akhil T, V',
      clientLocation: 'Kalpetta, Wayanad',
      clientPhone: '+91 93834 06185',
      unitNumber: '20261210-0002',
      items: items,
      materials: [],
      payments: [],
      totalAmount: summary.totalAmount,
      paidAmount: 0.0,
      balanceAmount: summary.totalAmount,
    );

    expect(bytes.length, greaterThan(0));
    final pdfStr = String.fromCharCodes(bytes);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(pdfStr).length, equals(2));
  });

  test('PdfPricingHelper and QuotationBuilder handle handwritten adjusted discount breakdown', () async {
    final items = [
      QuotationItem(
        roomName: 'Living Room',
        ceilingType: 'Gypsum Board',
        designName: 'Plain Ceiling',
        unit: 'Meter',
        length: 4,
        width: 3,
        height: 0,
        quantity: 1,
        area: 12.0,
        rate: 105.0,
        amount: 6000.00,
      ),
      QuotationItem(
        roomName: 'Dining Hall',
        ceilingType: 'Gypsum Board',
        designName: 'Cove Light',
        hasCove: true,
        unit: 'Meter',
        length: 4,
        width: 1.5,
        height: 0,
        quantity: 1,
        area: 6.0,
        rate: 105.0,
        amount: 4000.00,
      ),
      QuotationItem(
        roomName: 'Bedroom',
        ceilingType: 'Gypsum Board',
        designName: 'Square Design',
        hasCentralDesign: true,
        unit: 'Meter',
        length: 2,
        width: 2,
        height: 0,
        quantity: 1,
        area: 4.0,
        rate: 105.0,
        amount: 3000.00,
      ),
      QuotationItem(
        roomName: 'Kitchen',
        ceilingType: 'Gypsum Board',
        designName: 'Plain Ceiling',
        unit: 'Meter',
        length: 2,
        width: 1.5,
        height: 0,
        quantity: 1,
        area: 3.0,
        rate: 105.0,
        amount: 3386.55,
      ),
    ];

    // Case 1: Calculator overwrites totalAmount with manualAmount (14000.00) while items sum to 16386.55
    final calcPricing = PdfPricingHelper.resolve(
      items: items,
      totalAmount: 14000.0,
      manualAmount: 14000.0,
    );
    expect(calcPricing.hasAdjustedAmount, isTrue);
    expect(calcPricing.hasDiscount, isTrue);
    expect(calcPricing.originalTotal, closeTo(16386.55, 0.01));
    expect(calcPricing.finalTotal, closeTo(14000.0, 0.01));
    expect(calcPricing.discountAmount, closeTo(2386.55, 0.01));
    expect(PdfPricingHelper.formatAmount(calcPricing.originalTotal, '₹ '), equals('₹16,386.55'));
    expect(PdfPricingHelper.formatAmount(calcPricing.discountAmount, '₹ '), equals('₹2,386.55'));
    expect(PdfPricingHelper.formatAmount(calcPricing.finalTotal, '₹ '), equals('₹14,000.00'));

    // Case 2: Unadjusted / matching manualAmount produces no strikethrough or discount
    final unadjusted = PdfPricingHelper.resolve(
      items: items,
      totalAmount: 16386.55,
      manualAmount: 16386.55,
    );
    expect(unadjusted.hasAdjustedAmount, isFalse);
    expect(unadjusted.hasDiscount, isFalse);
    expect(unadjusted.discountAmount, equals(0.0));

    final bytes = await QuotationBuilder.generate(
      clientName: 'Akhil T, V',
      clientLocation: 'Kalpetta, Wayanad',
      clientPhone: '+91 93834 06185',
      unitNumber: '20261210-0003',
      items: items,
      materials: [],
      payments: [],
      totalAmount: 14000.0,
      paidAmount: 0.0,
      balanceAmount: 14000.0,
      manualAmount: 14000.0,
    );
    expect(bytes.length, greaterThan(0));
    expect(RegExp(r'/Type\s*/Page\b').allMatches(String.fromCharCodes(bytes)).length, equals(2));
  });
}