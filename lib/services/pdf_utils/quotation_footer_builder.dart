import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pdf_icons.dart';
import 'quotation_footer_signatures_helper.dart';

class QuotationFooterBuilder {
  static pw.Widget buildRevisionNote(String? note, double? original, double total, pw.Font font, pw.Font boldFont, NumberFormat currencyFormat) {
    if (note == null || note.trim().isEmpty) return pw.SizedBox.shrink();
    final safeOriginal = (original != null && original.isFinite) ? original : 0.0;
    final safeTotal = total.isFinite ? total : 0.0;
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.brown500, width: 1.5), color: PdfColors.orange50),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('NOTE ON COST VARIATION', style: pw.TextStyle(font: boldFont, fontSize: 10, color: PdfColors.brown900, letterSpacing: 1)),
        pw.SizedBox(height: 5),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Initial Estimate:', style: pw.TextStyle(font: font, fontSize: 9)), pw.Text(original != null ? currencyFormat.format(safeOriginal) : 'N/A', style: pw.TextStyle(font: boldFont, fontSize: 9))]),
        pw.SizedBox(height: 2),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Revised Estimate:', style: pw.TextStyle(font: font, fontSize: 9)), pw.Text(currencyFormat.format(safeTotal), style: pw.TextStyle(font: boldFont, fontSize: 9))]),
        pw.SizedBox(height: 5),
        pw.Divider(color: PdfColors.brown200, thickness: 0.5),
        pw.SizedBox(height: 5),
        pw.Text('Reason for Variation: ${note.trim()}', style: pw.TextStyle(font: font, fontSize: 9, fontStyle: pw.FontStyle.italic)),
      ]),
    );
  }

  static pw.Widget buildRepeatingFooter(
    pw.Context context, String companyName, pw.Font font, pw.Font boldFont, {
    String? bankName, String? accountName, String? accountNumber, String? ifsc, String? upiId,
    bool includeBankDetails = false, pw.MemoryImage? signatureImage,
  }) {
    final safeName = companyName.trim().isEmpty ? 'PREMIUM CEILING MASTERS | WAYANAD' : companyName.trim();
    final hasBank = includeBankDetails && ((accountNumber != null && accountNumber.isNotEmpty) || (upiId != null && upiId.isNotEmpty));
    return pw.Column(children: [
      pw.Divider(color: PdfColors.brown200, thickness: 0.5),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Prepared By:', style: pw.TextStyle(font: font, fontSize: 7.5, color: PdfColors.grey700)),
          pw.SizedBox(height: 2),
          pw.Text(safeName, style: pw.TextStyle(font: boldFont, fontSize: 9.5, color: PdfColors.brown900)),
          pw.SizedBox(height: 1),
          pw.Text('Proprietor, Premium Ceiling Masters | Wayanad', style: pw.TextStyle(font: font, fontSize: 7.5, color: PdfColors.grey700)),
          pw.SizedBox(height: 4),
          pw.Row(children: [
            PdfIcons.buildContactItem(PdfIcons.phoneIcon(), 'Mob: 93 83 40 61 85', 'tel:9383406185', font),
            pw.SizedBox(width: 8),
            PdfIcons.buildContactItem(PdfIcons.emailIcon(), 'Email: markinteriors174@gmail.com', 'mailto:markinteriors174@gmail.com', font),
          ]),
          if (hasBank) QuotationFooterSignaturesHelper.buildBankBox(bankName, accountName, accountNumber, ifsc, upiId, font, boldFont),
        ]),
      ]),
    ]);
  }

  static pw.Widget buildFinalSignatures(pw.Font font, pw.Font boldFont, {pw.MemoryImage? sealImage, pw.MemoryImage? signatureImage, pw.MemoryImage? clientSignatureImage}) =>
      QuotationFooterSignaturesHelper.buildFinalSignatures(font, boldFont, sealImage: sealImage, signatureImage: signatureImage, clientSignatureImage: clientSignatureImage);
}
