import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../models/client_model.dart';
import '../../../utils/calculator_utils.dart';
import 'pdf_image_helper.dart';
import 'pdf_text_helper.dart';

class SiteProfitPdfBuilder {
  static Future<Uint8List> generatePdf({
    required Client client,
    required List<Map<String, dynamic>> items,
    required double totalIncome,
    required double totalExpenses,
    required double netProfit,
  }) async {
    final fonts = await PdfImageHelper.loadFonts();
    final pdf = pw.Document(theme: PdfTextHelper.buildTheme(fonts));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFF0F172A),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('PCM WAYANAD -- PROFIT & LOSS STATEMENT', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                    pw.Text('Site: ${client.unitNumber}', style: pw.TextStyle(fontSize: 10, color: PdfColors.amber)),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Text('ITEMIZED EXPENSES & INCOME BREAKDOWN (ചെലവ് & വരവ് വിവരണം):', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                color: const PdfColor.fromInt(0xFFE2E8F0),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(flex: 3, child: pw.Text('ITEM / CATEGORY (പേര്)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('AMOUNT (₹)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                  ],
                ),
              ),
              ...items.map((item) {
                final name = item['name'] as String? ?? '';
                final amt = (item['amount'] as num?)?.toDouble() ?? 0.0;
                return pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(flex: 3, child: pw.Text(name, style: const pw.TextStyle(fontSize: 8.5))),
                      pw.Expanded(flex: 2, child: pw.Text('₹${CalculatorUtils.formatIndianCurrency(amt)}', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                    ],
                  ),
                );
              }),
              pw.Spacer(),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFFFEF3C7),
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: const PdfColor.fromInt(0xFFF59E0B)),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text('Total Income (വരവ്):', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('₹${CalculatorUtils.formatIndianCurrency(totalIncome)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                    ]),
                    pw.SizedBox(height: 4),
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text('Total Expenses (ചെലവ്):', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('₹${CalculatorUtils.formatIndianCurrency(totalExpenses)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                    ]),
                    pw.Divider(height: 8),
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text('NET PROFIT (ലാഭം):', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                      pw.Text('₹${CalculatorUtils.formatIndianCurrency(netProfit)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: netProfit >= 0 ? PdfColors.green900 : PdfColors.red900)),
                    ]),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }
}
