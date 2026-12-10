import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/quotation.dart';
import '../../utils/calculator_utils.dart';
import 'pdf_image_helper.dart';
import 'pdf_pricing_helper.dart';

class PdfFinancialSummaryHelper {
  static const _black = PdfColor.fromInt(0xFF111111);
  static const _gold = PdfColor.fromInt(0xFFD4AF37);
  static const _greyBg = PdfColor.fromInt(0xFFF5F5F5);

  static pw.Widget buildFinancialBanner({
    required PdfPricingBreakdown pricing,
    required LoadedFonts fonts,
    required String currencySymbol,
    required double totalPaidAmount,
    required double remainingTotal,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 4),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(color: _greyBg, border: pw.Border.all(color: _gold), borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          pw.Expanded(
            child: pw.Column(children: [
              pw.Text(pricing.hasAdjustedAmount ? 'FINAL ADJUSTED TOTAL' : 'TOTAL AMOUNT', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700, font: fonts.bold, fontFallback: fonts.boldFallback)),
              PdfPricingHelper.buildAdjustedTotalLine(pricing: pricing, fonts: fonts, currencySymbol: currencySymbol, fontSize: 11, finalColor: _black),
              if (pricing.hasDiscount)
                pw.Text('Discount: ${PdfPricingHelper.formatAmount(pricing.discountAmount, currencySymbol)}', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.green800, font: fonts.bold, fontFallback: fonts.boldFallback)),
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
    final visibleArea = items.where((it) => !it.isHidden).fold(0.0, (s, i) => s + CalculatorUtils.getNormalizedAreaSqFt(i));
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(color: _greyBg, border: pw.Border.all(color: _gold), borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Column(children: [
        _row('TOTAL ITEMS:', '${items.length}', fonts: fonts),
        _row('TOTAL ROOMS:', '${items.length}', fonts: fonts),
        _row('TOTAL AREA:', '${visibleArea.toStringAsFixed(2)} m²', fonts: fonts),
        pw.Divider(color: _gold),
        if (pricing.hasAdjustedAmount) ...[
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2),
            child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text('FINAL ADJUSTED TOTAL:', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _black, font: fonts.bold, fontFallback: fonts.boldFallback)),
              PdfPricingHelper.buildAdjustedTotalLine(pricing: pricing, fonts: fonts, currencySymbol: currencySymbol, fontSize: 10.5, finalColor: const PdfColor.fromInt(0xFF1E3A8A)),
            ]),
          ),
          if (pricing.hasDiscount) _row('DISCOUNT:', '-${PdfPricingHelper.formatAmount(pricing.discountAmount, currencySymbol)}', color: PdfColors.green800, isBold: true, fonts: fonts),
        ] else
          _row('TOTAL AMOUNT:', PdfPricingHelper.formatAmount(pricing.finalTotal, currencySymbol), isBold: true, fonts: fonts),
        _row('TOTAL PAID AMOUNT:', PdfPricingHelper.formatAmount(totalPaidAmount, currencySymbol), color: PdfColors.green800, fonts: fonts),
        _row('BALANCE DUE:', PdfPricingHelper.formatAmount(remainingTotal, currencySymbol), color: PdfColors.red800, isBold: true, fonts: fonts),
      ]),
    );
  }

  static pw.Widget _row(String label, String value, {PdfColor? color, bool isBold = false, required LoadedFonts fonts}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 9, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, font: isBold ? fonts.bold : fonts.regular, fontFallback: isBold ? fonts.boldFallback : fonts.regularFallback)),
          pw.Text(value, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: color ?? PdfColors.black, font: fonts.bold, fontFallback: fonts.boldFallback)),
        ]),
      );
}
