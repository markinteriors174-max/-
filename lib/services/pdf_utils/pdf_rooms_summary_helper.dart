import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/quotation.dart';
import 'pdf_image_helper.dart';
import 'pdf_pricing_helper.dart';

class RoomsBreakdown {
  final int totalRooms;
  final int plainCount;
  final int coveCount;
  final int centerCount;
  final double totalAmount;

  const RoomsBreakdown({
    required this.totalRooms,
    required this.plainCount,
    required this.coveCount,
    required this.centerCount,
    required this.totalAmount,
  });
}

class PdfRoomsSummaryHelper {
  static RoomsBreakdown summarize(List<QuotationItem> items) {
    int plainCount = 0;
    int coveCount = 0;
    int centerCount = 0;
    double totalAmount = 0.0;

    for (final item in items) {
      totalAmount += item.amount.isFinite ? item.amount : 0.0;
      final dName = item.designName.toLowerCase();
      final cType = item.ceilingType.toLowerCase();
      final isCove = item.hasCove || dName.contains('cove') || cType.contains('cove');
      final isCenter = item.hasCentralDesign ||
          dName.contains('center') ||
          dName.contains('central') ||
          dName.contains('square') ||
          dName.contains('round') ||
          cType.contains('center') ||
          cType.contains('central') ||
          cType.contains('square') ||
          cType.contains('round');

      if (isCove) coveCount++;
      if (isCenter) centerCount++;
      if (!isCove && !isCenter) plainCount++;
    }

    return RoomsBreakdown(
      totalRooms: items.length,
      plainCount: plainCount,
      coveCount: coveCount,
      centerCount: centerCount,
      totalAmount: totalAmount,
    );
  }

  static pw.Widget buildBottomRoomsSummary({
    required List<QuotationItem> items,
    required LoadedFonts fonts,
    required String currencySymbol,
    PdfPricingBreakdown? pricing,
  }) {
    final s = summarize(items);
    final effectivePricing = pricing ??
        PdfPricingBreakdown(
          originalTotal: s.totalAmount,
          finalTotal: s.totalAmount,
          discountAmount: 0.0,
          hasAdjustedAmount: false,
          hasDiscount: false,
        );
    const primaryBlack = PdfColor.fromInt(0xFF111111);
    const goldColor = PdfColor.fromInt(0xFFD4AF37);

    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 5, bottom: 4),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFFFFBEB),
        border: pw.Border.all(color: goldColor, width: 1.0),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Total Rooms: ${s.totalRooms}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: primaryBlack, font: fonts.bold, fontFallback: fonts.boldFallback)),
                pw.SizedBox(height: 2.5),
                pw.Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  children: [
                    _countBadge('Plain Ceiling:', s.plainCount, fonts),
                    _countBadge('Cove Ceiling:', s.coveCount, fonts),
                    _countBadge('Center Design:', s.centerCount, fonts),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                effectivePricing.hasAdjustedAmount ? 'FINAL ADJUSTED TOTAL' : 'TOTAL AMOUNT',
                style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700, font: fonts.bold, fontFallback: fonts.boldFallback),
              ),
              if (effectivePricing.hasAdjustedAmount) ...[
                PdfPricingHelper.buildAdjustedTotalLine(
                  pricing: effectivePricing,
                  fonts: fonts,
                  currencySymbol: currencySymbol,
                  fontSize: 10.5,
                  finalColor: primaryBlack,
                ),
                if (effectivePricing.hasDiscount)
                  pw.Text(
                    'Discount: ${PdfPricingHelper.formatAmount(effectivePricing.discountAmount, currencySymbol)}',
                    style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green800, font: fonts.bold, fontFallback: fonts.boldFallback),
                  ),
              ] else
                pw.Text(
                  PdfPricingHelper.formatAmount(s.totalAmount, currencySymbol),
                  style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: primaryBlack, font: fonts.bold, fontFallback: fonts.boldFallback),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _countBadge(String label, int count, LoadedFonts fonts) {
    return pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(text: '$label ', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey800, font: fonts.regular, fontFallback: fonts.regularFallback)),
          pw.TextSpan(text: '$count', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.brown900, font: fonts.bold, fontFallback: fonts.boldFallback)),
        ],
      ),
    );
  }
}
