import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class QuotationFooterSignaturesHelper {
  static pw.Widget buildBankBox(String? bankName, String? accountName, String? accountNumber, String? ifsc, String? upiId, pw.Font font, pw.Font boldFont) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 5),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(color: const PdfColor.fromInt(0xfff5f5f5), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)), border: pw.Border.all(color: PdfColors.grey300, width: 0.5)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('BANK DETAILS & PAYMENT', style: pw.TextStyle(font: boldFont, fontSize: 7, color: PdfColors.brown900, letterSpacing: 0.8)),
        pw.SizedBox(height: 3),
        if (accountNumber != null && accountNumber.isNotEmpty) ...[
          pw.Text('A/C Name: ${accountName ?? ""}', style: pw.TextStyle(font: font, fontSize: 7, color: PdfColors.grey800)),
          pw.Row(children: [pw.Text('Bank: ${bankName ?? ""}  |  ', style: pw.TextStyle(font: font, fontSize: 7, color: PdfColors.grey800)), pw.Text('IFSC: ${ifsc ?? ""}', style: pw.TextStyle(font: font, fontSize: 7, color: PdfColors.grey800))]),
          pw.SizedBox(height: 1),
          pw.Text('A/C No: $accountNumber', style: pw.TextStyle(font: boldFont, fontSize: 7.5, color: PdfColors.black)),
        ],
        if (upiId != null && upiId.isNotEmpty) ...[pw.SizedBox(height: 2), pw.Text('UPI ID: $upiId', style: pw.TextStyle(font: boldFont, fontSize: 7.5, color: PdfColors.black))],
      ]),
    );
  }

  static pw.Widget buildFinalSignatures(pw.Font font, pw.Font boldFont, {pw.MemoryImage? sealImage, pw.MemoryImage? signatureImage, pw.MemoryImage? clientSignatureImage}) {
    return pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Container(
          height: 40, width: 110,
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300, style: pw.BorderStyle.dashed)),
          alignment: pw.Alignment.center,
          child: pw.Text('Awaiting Signature', style: pw.TextStyle(font: font, fontSize: 7.5, color: PdfColors.grey500, fontStyle: pw.FontStyle.italic)),
        ),
        pw.SizedBox(height: 2),
        pw.Text('Client Digital Approval', style: pw.TextStyle(font: font, fontSize: 7.5, color: PdfColors.black, fontStyle: pw.FontStyle.italic)),
      ]),
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
        if (signatureImage != null) pw.Container(height: 45, child: pw.Image(signatureImage, width: 100, fit: pw.BoxFit.contain)),
        pw.Text('Authorized Signatory', style: pw.TextStyle(font: font, fontSize: 7.5, color: PdfColors.black, fontStyle: pw.FontStyle.italic)),
        pw.SizedBox(height: 2),
        if (sealImage != null) ...[pw.Image(sealImage, width: 55, height: 55), pw.SizedBox(height: 2)],
        pw.Text('Madhusoodanan A S', style: pw.TextStyle(font: boldFont, fontSize: 9.5, color: PdfColors.black)),
        pw.SizedBox(height: 1),
        pw.Text('Premium Ceiling Masters • PCM WAYANAD', style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.brown800)),
      ]),
    ]);
  }
}
