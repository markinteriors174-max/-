import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/quotation.dart';
import '../../utils/calculator_utils.dart';
import 'pdf_image_helper.dart';

class PdfPricingBreakdown {
  final double originalTotal;
  final double finalTotal;
  final double discountAmount;
  final bool hasAdjustedAmount;
  final bool hasDiscount;

  const PdfPricingBreakdown({
    required this.originalTotal,
    required this.finalTotal,
    required this.discountAmount,
    required this.hasAdjustedAmount,
    required this.hasDiscount,
  });
}

class PdfPricingHelper {
  static PdfPricingBreakdown resolve({
    required List<QuotationItem> items,
    required double totalAmount,
    required double manualAmount,
    double? originalAmount,
    bool includeWastage = false,
  }) {
    final visibleItems = items.where((it) => !it.isHidden);
    final rawItemsSum = visibleItems.fold<double>(
      0.0,
      (sum, item) => sum + (item.amount.isFinite ? item.amount : 0.0),
    );
    final calculatedFromItems = rawItemsSum * (includeWastage ? 1.05 : 1.0);
    final safeTotal = totalAmount.isFinite ? totalAmount : 0.0;
    final safeManual = manualAmount.isFinite ? manualAmount : 0.0;
    final safeOrigParam = (originalAmount != null && originalAmount.isFinite && originalAmount > 0)
        ? originalAmount
        : 0.0;

    final double finalTotal = safeManual > 0
        ? safeManual
        : (safeTotal > 0 ? safeTotal : calculatedFromItems);

    double resolvedOriginal;
    if (safeManual > 0) {
      if (safeOrigParam > 0) {
        resolvedOriginal = safeOrigParam;
      } else if (safeTotal > 0 && (safeTotal - safeManual).abs() > 0.01) {
        resolvedOriginal = safeTotal;
      } else if (calculatedFromItems > 0) {
        resolvedOriginal = calculatedFromItems;
      } else {
        resolvedOriginal = safeManual;
      }
    } else {
      resolvedOriginal = finalTotal;
    }

    final bool hasAdjusted = safeManual > 0 && (resolvedOriginal - finalTotal).abs() > 0.01;
    final double diff = double.parse((resolvedOriginal - finalTotal).toStringAsFixed(2));
    final bool hasDiscount = hasAdjusted && diff > 0.01;

    return PdfPricingBreakdown(
      originalTotal: resolvedOriginal,
      finalTotal: finalTotal,
      discountAmount: hasDiscount ? diff : 0.0,
      hasAdjustedAmount: hasAdjusted,
      hasDiscount: hasDiscount,
    );
  }

  static String formatAmount(double amount, String currencySymbol) {
    final prefix = currencySymbol.trim();
    final formatted = CalculatorUtils.formatIndianCurrency(amount);
    return prefix.startsWith('Rs') ? '$prefix $formatted' : '$prefix$formatted';
  }

  static pw.Widget buildAdjustedTotalLine({
    required PdfPricingBreakdown pricing,
    required LoadedFonts fonts,
    required String currencySymbol,
    double fontSize = 11,
    PdfColor finalColor = const PdfColor.fromInt(0xFF111111),
  }) {
    if (!pricing.hasAdjustedAmount) {
      return pw.Text(
        formatAmount(pricing.finalTotal, currencySymbol),
        style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold, color: finalColor, font: fonts.bold, fontFallback: fonts.boldFallback),
      );
    }

    return pw.Wrap(
      spacing: 5,
      runSpacing: 1,
      crossAxisAlignment: pw.WrapCrossAlignment.center,
      children: [
        pw.Text(
          formatAmount(pricing.originalTotal, currencySymbol),
          style: pw.TextStyle(fontSize: fontSize - 2, color: PdfColors.grey700, decoration: pw.TextDecoration.lineThrough, font: fonts.regular, fontFallback: fonts.regularFallback),
        ),
        pw.Text(
          formatAmount(pricing.finalTotal, currencySymbol),
          style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold, color: finalColor, font: fonts.bold, fontFallback: fonts.boldFallback),
        ),
      ],
    );
  }
}
