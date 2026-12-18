import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../utils/calculator_utils.dart';

class HandoverPdfWidgetsHelper {
  static pw.Widget buildHeader() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: const pw.BoxDecoration(color: PdfColors.blueGrey900),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('PCM WAYANAD', style: pw.TextStyle(color: PdfColors.white, fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text('PREMIUM CEILING MASTERS', style: const pw.TextStyle(color: PdfColors.blueGrey100, fontSize: 10)),
            ],
          ),
          pw.Text('HANDOVER CERTIFICATE', style: pw.TextStyle(color: PdfColors.amber300, fontSize: 13, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget buildSummaryTable({required double totalContract, required double extraWorkTotal, required double advanceReceived, required double balanceDue}) {
    final effTotal = totalContract + extraWorkTotal;
    final effBalance = balanceDue + extraWorkTotal;

    return pw.TableHelper.fromTextArray(
      headers: ['DESCRIPTION', 'AMOUNT (RS.)'],
      data: [
        ['Initial Contract Amount', CalculatorUtils.formatIndianCurrency(totalContract)],
        if (extraWorkTotal > 0) ['Extra Work / Change Order Total', CalculatorUtils.formatIndianCurrency(extraWorkTotal)],
        ['FINAL TOTAL CONTRACT VALUE', CalculatorUtils.formatIndianCurrency(effTotal)],
        ['Total Payments Received', CalculatorUtils.formatIndianCurrency(advanceReceived)],
        ['NET BALANCE DUE', CalculatorUtils.formatIndianCurrency(effBalance)],
      ],
      headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellAlignment: pw.Alignment.centerLeft,
    );
  }
}
