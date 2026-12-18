import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/client_model.dart';
import 'handover_pdf_widgets_helper.dart';
import 'pdf_image_helper.dart';
import 'pdf_text_helper.dart';

class HandoverPdfBuilder {
  static Future<Uint8List> buildPdf({
    required Client client,
    double extraWorkTotal = 0.0,
    String? handoverDate,
  }) async {
    final fonts = await PdfImageHelper.loadFonts();
    final pdf = pw.Document(theme: PdfTextHelper.buildTheme(fonts));

    final hDate = handoverDate ?? DateTime.now().toString().split(' ').first;
    final normName = PdfTextHelper.sanitizePdfText(client.clientName.toUpperCase(), fonts: fonts);
    final normUnit = PdfTextHelper.sanitizePdfText(client.unitNumber.toUpperCase(), fonts: fonts);
    final normLoc = PdfTextHelper.sanitizePdfText(client.siteLocation, fonts: fonts);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              HandoverPdfWidgetsHelper.buildHeader(),
              pw.SizedBox(height: 16),
              pw.Center(child: pw.Text('WORK COMPLETION & HANDOVER CERTIFICATE', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900))),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Client Name: $normName', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 4),
                    pw.Text('Site ID / Unit: $normUnit', style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 4),
                    pw.Text('Location: $normLoc', style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 4),
                    pw.Text('Handover Date: $hDate', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Text('FINAL WORK SUMMARY', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900)),
              pw.SizedBox(height: 6),
              HandoverPdfWidgetsHelper.buildSummaryTable(
                totalContract: client.totalContractAmount,
                extraWorkTotal: extraWorkTotal,
                advanceReceived: client.advanceReceived,
                balanceDue: client.balanceDue,
              ),
              pw.SizedBox(height: 14),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(color: PdfColors.blue50, border: pw.Border.all(color: PdfColors.blue300), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('QUALITY GUARANTEE & WARRANTY NOTE', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    pw.SizedBox(height: 4),
                    pw.Text('This is to certify that all Gypsum Ceiling & interior work for Site $normUnit has been completed in accordance with PCM Wayanad quality standards. Includes 10-Year Service Guarantee.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey900)),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(children: [pw.Container(width: 120, height: 1, color: PdfColors.grey600), pw.SizedBox(height: 4), pw.Text('Client Acceptance', style: const pw.TextStyle(fontSize: 9))]),
                  pw.Column(children: [pw.Container(width: 120, height: 1, color: PdfColors.grey600), pw.SizedBox(height: 4), pw.Text('Authorized PCM Manager', style: const pw.TextStyle(fontSize: 9))]),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
