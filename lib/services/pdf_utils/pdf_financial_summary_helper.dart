import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/quotation.dart';
import '../../utils/calculator_utils.dart';
import 'pdf_image_helper.dart';
import 'pdf_pricing_helper.dart';

class PdfFinancialSummaryHelper {
  static const _black = PdfColor.fromInt(0xFF111111);
  static const _gold = PdfColor.fromInt(0xFFD4AF37);
  static const _greyBg = PdfColor.fromInt(0xFFF9F9F9);

  static pw.Widget buildFinancialBanner({
    required PdfPricingBreakdown pricing,
    required LoadedFonts fonts,
    required String currencySymbol,
    required double totalPaidAmount,
    required double remainingTotal,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 4, bottom: 4),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(color: _greyBg, border: pw.Border.all(color: _gold, width: 1.2), borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          pw.Expanded(
            child: pw.Column(children: [
              pw.Text(pricing.hasAdjustedAmount ? 'FINAL ADJUSTED TOTAL' : 'GRAND TOTAL (NO GST)', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey800, font: fonts.bold, fontFallback: fonts.boldFallback)),
              PdfPricingHelper.buildAdjustedTotalLine(pricing: pricing, fonts: fonts, currencySymbol: currencySymbol, fontSize: 11, finalColor: _black),
            ]),
          ),
          _metricCol('TOTAL PAID', PdfPricingHelper.formatAmount(totalPaidAmount, currencySymbol), PdfColors.green800, fonts),
          _metricCol('BALANCE DUE', PdfPricingHelper.formatAmount(remainingTotal, currencySymbol), PdfColors.red800, fonts),
        ],
      ),
    );
  }

  static pw.Widget _metricCol(String label, String value, PdfColor color, LoadedFonts fonts) => pw.Expanded(
        child: pw.Column(children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 8, color: color, font: fonts.bold, fontFallback: fonts.boldFallback)),
          pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: color, font: fonts.bold, fontFallback: fonts.boldFallback)),
        ]),
      );

  static pw.Widget buildBottomTotalsCard({
    required List<QuotationItem> items,
    required PdfPricingBreakdown pricing,
    required LoadedFonts fonts,
    required String currencySymbol,
    required double totalPaidAmount,
    required double remainingTotal,
  }) {
    final visibleItems = items.where((it) => !it.isHidden);
    final visibleArea = visibleItems.fold(0.0, (s, i) => s + CalculatorUtils.getNormalizedAreaSqFt(i));
    final rawItemsSum = visibleItems.fold(0.0, (s, i) => s + (i.amount.isFinite ? i.amount : 0.0));
    final subtotal = pricing.hasAdjustedAmount ? pricing.originalTotal : (rawItemsSum > 0 ? rawItemsSum : pricing.finalTotal);
    final grandTotal = pricing.finalTotal > 0 ? pricing.finalTotal : subtotal;

    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 4),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: _greyBg,
        border: pw.Border.all(color: _gold, width: 1.5),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          _row('TOTAL AREA:', '${visibleArea.toStringAsFixed(2)} m²', fonts: fonts),
          _row('Room / Work Subtotal:', PdfPricingHelper.formatAmount(subtotal, currencySymbol), fonts: fonts),
          if (pricing.hasDiscount)
            _row('Extra Work / Discount:', '-${PdfPricingHelper.formatAmount(pricing.discountAmount, currencySymbol)}', color: PdfColors.green800, isBold: true, fonts: fonts),
          if (totalPaidAmount > 0)
            _row('Total Paid:', PdfPricingHelper.formatAmount(totalPaidAmount, currencySymbol), color: PdfColors.green800, isBold: true, fonts: fonts),
          if (remainingTotal > 0 || totalPaidAmount > 0)
            _row('Balance Due:', PdfPricingHelper.formatAmount(remainingTotal, currencySymbol), color: PdfColors.red800, isBold: true, fonts: fonts),
          pw.SizedBox(height: 4),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: pw.BoxDecoration(
              color: _gold,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('GRAND TOTAL (NO GST):', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _black, font: fonts.bold, fontFallback: fonts.boldFallback)),
                pw.Text(PdfPricingHelper.formatAmount(grandTotal, currencySymbol), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _black, font: fonts.bold, fontFallback: fonts.boldFallback)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _row(String label, String value, {PdfColor? color, bool isBold = false, required LoadedFonts fonts}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 9, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, font: isBold ? fonts.bold : fonts.regular, fontFallback: isBold ? fonts.boldFallback : fonts.regularFallback)),
            pw.Text(value, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: color ?? _black, font: fonts.bold, fontFallback: fonts.boldFallback)),
          ],
        ),
      );
}
