import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../../models/quotation.dart';
import 'pdf_widgets.dart';
import '../../../utils/calculator_utils.dart';
import '../../../utils/pcm_math_engine.dart';

class QuotationRowBuilder {
  static double _getFactor(String unit) {
    return PcmMathEngine.getUnitConversionFactor(unit);
  }

  static pw.TableRow buildRoomHeaderRow(
      String roomName,
      double roomTotal,
      pw.Font boldFont,
      NumberFormat currencyFormat, {
        String? floor,
        String? roomNumber,
        String? colorPattern,
      }) {
    final safeRoomName = roomName.trim().isEmpty ? 'GENERAL' : roomName.trim();
    final safeTotal = roomTotal.isFinite ? roomTotal : 0.0;

    final List<String> details = [];
    if (floor != null && floor.isNotEmpty && floor != 'Ground Floor') details.add(floor.toUpperCase());
    if (roomNumber != null && roomNumber.isNotEmpty) details.add('RM #$roomNumber');
    if (colorPattern != null && colorPattern.isNotEmpty && colorPattern != 'None') details.add('THEME: $colorPattern');

    final String fullTitle = details.isNotEmpty
        ? '${safeRoomName.toUpperCase()} [${details.join(' | ')}]'
        : safeRoomName.toUpperCase();

    return pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.brown50),
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: pw.Text(
            fullTitle,
            style: pw.TextStyle(font: boldFont, fontSize: 8.5, color: PdfColors.brown900),
          ),
        ),
        pw.SizedBox(),
        pw.SizedBox(),
        pw.SizedBox(),
        pw.SizedBox(),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Total: ${currencyFormat.format(safeTotal)}',
              style: pw.TextStyle(font: boldFont, fontSize: 8.5, color: PdfColors.brown900),
            ),
          ),
        ),
      ],
    );
  }

  static pw.TableRow buildDesignHeaderRow(
      String designName,
      double designTotal,
      pw.Font boldFont,
      NumberFormat currencyFormat,
      ) {
    final safeDesignName = designName.trim().isEmpty ? 'STANDARD DESIGN' : designName.trim();
    final safeTotal = designTotal.isFinite ? designTotal : 0.0;
    return pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.purple50),
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: pw.Text(
            safeDesignName.toUpperCase(),
            style: pw.TextStyle(font: boldFont, fontSize: 8, color: PdfColors.black),
          ),
        ),
        pw.SizedBox(),
        pw.SizedBox(),
        pw.SizedBox(),
        pw.SizedBox(),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Sub: ${currencyFormat.format(safeTotal)}',
              style: pw.TextStyle(font: boldFont, fontSize: 8, color: PdfColors.black),
            ),
          ),
        ),
      ],
    );
  }

  static pw.TableRow buildPlainItemRow(
      QuotationItem item,
      pw.Font font,
      pw.Font boldFont,
      NumberFormat currencyFormat,
      ) {
    final double totalPlainSqFt = CalculatorUtils.getNormalizedAreaSqFt(item);
    final double totalCost = totalPlainSqFt * item.rate;

    final String unitLabel = item.unit.isNotEmpty ? item.unit : 'Meter';
    final String areaDisplay = '${totalPlainSqFt.toStringAsFixed(2)} m²';

    return pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xfff8fafc)),
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 16, top: 4, bottom: 4, right: 4),
          child: pw.Text(
            'PLAIN DESIGN',
            style: pw.TextStyle(font: boldFont, fontSize: 8),
          ),
        ),
        PdfWidgets.tableCell(
          '${item.length.toStringAsFixed(2)} x ${item.width.toStringAsFixed(2)} $unitLabel',
          font: font,
          fontSize: 7.5,
        ),
        PdfWidgets.tableCell(item.quantity.toInt().toString(), font: font, fontSize: 7.5),
        PdfWidgets.tableCell(areaDisplay, font: font, fontSize: 7.5),
        PdfWidgets.tableCell('${currencyFormat.format(item.rate)} /m', font: font, fontSize: 7.5),
        PdfWidgets.tableCell(
          currencyFormat.format(totalCost),
          font: boldFont,
          isBold: true,
          fontSize: 7.5,
        ),
      ],
    );
  }

  static pw.TableRow buildCoveDesignRow(
      QuotationItem item,
      pw.Font font,
      pw.Font boldFont,
      NumberFormat currencyFormat,
      ) {
    final double totalSqFt = CalculatorUtils.getNormalizedAreaSqFt(item);
    final double rate = item.coveRate > 0 ? item.coveRate : item.rate;
    final double totalCost = totalSqFt * rate;

    final String unitLabel = item.unit.isNotEmpty ? item.unit : 'Meter';
    final String areaDisplay = '${totalSqFt.toStringAsFixed(2)} m²';

    double displayLength = item.coveLength > 0 ? item.coveLength : item.length;
    double displayWidth = item.coveWidth > 0 ? item.coveWidth : item.width;

    return pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.green50),
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 24, top: 4, bottom: 4, right: 4),
          child: pw.Text(
            'COVE DESIGN',
            style: pw.TextStyle(font: boldFont, fontSize: 8, color: PdfColors.black),
          ),
        ),
        PdfWidgets.tableCell(
          '${displayLength.toStringAsFixed(2)} x ${displayWidth.toStringAsFixed(2)} $unitLabel',
          font: font,
          fontSize: 7.5,
        ),
        PdfWidgets.tableCell(item.quantity.toInt().toString(), font: font, fontSize: 7.5),
        PdfWidgets.tableCell(areaDisplay, font: font, fontSize: 7.5),
        PdfWidgets.tableCell('${currencyFormat.format(rate)} /m', font: font, fontSize: 7.5),
        PdfWidgets.tableCell(
          currencyFormat.format(totalCost),
          font: boldFont,
          isBold: true,
          fontSize: 7.5,
          color: PdfColors.black,
        ),
      ],
    );
  }

  static pw.TableRow buildCentralDesignRow(
      QuotationItem item,
      pw.Font font,
      pw.Font boldFont,
      NumberFormat currencyFormat,
      ) {
    final double totalSqFt = CalculatorUtils.getNormalizedAreaSqFt(item);
    final double rate = item.centralRate > 0 ? item.centralRate : item.rate;
    final double totalCost = totalSqFt * rate;

    final String unitLabel = item.unit.isNotEmpty ? item.unit : 'Meter';
    final String areaDisplay = '${totalSqFt.toStringAsFixed(2)} m²';

    final name = item.designName.toLowerCase();
    final isRound = name.contains('round') || name.contains('curve') || name.contains('custom') || name.contains('circle') || name.contains('radius');
    final String centerLabel = isRound ? 'ROUND DESIGN' : 'CENTER DESIGN';

    return pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.blue50),
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 24, top: 4, bottom: 4, right: 4),
          child: pw.Text(
            centerLabel,
            style: pw.TextStyle(font: boldFont, fontSize: 8, color: PdfColors.black),
          ),
        ),
        PdfWidgets.tableCell(
          '${item.centralLength.toStringAsFixed(2)} x ${item.centralWidth.toStringAsFixed(2)} $unitLabel',
          font: font,
          fontSize: 7.5,
        ),
        PdfWidgets.tableCell(item.quantity.toInt().toString(), font: font, fontSize: 7.5),
        PdfWidgets.tableCell(areaDisplay, font: font, fontSize: 7.5),
        PdfWidgets.tableCell('${currencyFormat.format(rate)} /m', font: font, fontSize: 7.5),
        PdfWidgets.tableCell(
          currencyFormat.format(totalCost),
          font: boldFont,
          isBold: true,
          fontSize: 7.5,
          color: PdfColors.black,
        ),
      ],
    );
  }

  static pw.TableRow buildItemRow(
      QuotationItem item,
      pw.Font font,
      pw.Font boldFont,
      NumberFormat currencyFormat,
      ) {
    return buildPlainItemRow(item, font, boldFont, currencyFormat);
  }
}
