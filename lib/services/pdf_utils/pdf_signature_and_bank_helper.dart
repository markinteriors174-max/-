import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../company_bank_settings_service.dart';
import '../safe_preferences.dart';

class PdfSignatureAndBankHelper {
  static Future<pw.MemoryImage?> _loadPrefImage(String prefKey) async {
    try {
      final prefs = await SafePreferences.getInstance();
      final raw = (prefs?.getString(prefKey) ?? '').trim();
      if (raw.startsWith('data:image') && raw.contains(',')) {
        final b64 = raw.split(',').last.trim();
        final bytes = base64Decode(b64);
        if (bytes.isNotEmpty) return pw.MemoryImage(bytes);
      }
    } catch (_) {}
    return null;
  }

  static Future<pw.MemoryImage?> loadSavedSignature() => _loadPrefImage('signature_path');
  static Future<pw.MemoryImage?> loadSavedSeal() => _loadPrefImage('seal_path');

  static pw.Widget _cell(String label, String val, PdfColor bg, pw.Font reg, pw.Font bold, PdfColor dark) =>
      pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: pw.BoxDecoration(color: bg, borderRadius: pw.BorderRadius.circular(3)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#475569'), font: bold)),
            pw.Text(val, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: dark, font: bold)),
          ]),
        ),
      );

  static pw.Widget buildBankDetailsBox(
    CompanyBankDetails bank,
    pw.Font regularFont,
    pw.Font boldFont,
    PdfColor accent,
    PdfColor primaryBlack,
  ) {
    final navy = PdfColor.fromHex('#101828');
    final gold = PdfColor.fromHex('#FACC15');
    return pw.Container(
      decoration: pw.BoxDecoration(border: pw.Border.all(color: navy, width: 0.9), borderRadius: pw.BorderRadius.circular(5)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, mainAxisSize: pw.MainAxisSize.min, children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(color: navy, borderRadius: const pw.BorderRadius.vertical(top: pw.Radius.circular(4))),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('BANKING & PAYMENT ACCOUNT DETAILS', style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: gold, font: boldFont)),
            pw.Text('UPI: ${bank.upiId}', style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white, font: boldFont)),
          ]),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Column(children: [
            pw.Row(children: [
              _cell('BANK NAME', bank.bankName, PdfColor.fromHex('#EFF6FF'), regularFont, boldFont, primaryBlack),
              pw.SizedBox(width: 6),
              _cell('ACCOUNT HOLDER', bank.accountName, PdfColor.fromHex('#FEFCE8'), regularFont, boldFont, primaryBlack),
            ]),
            pw.SizedBox(height: 5),
            pw.Row(children: [
              _cell('ACCOUNT NUMBER', bank.accountNumber, PdfColor.fromHex('#ECFDF5'), regularFont, boldFont, primaryBlack),
              pw.SizedBox(width: 6),
              _cell('IFSC CODE', bank.ifsc, PdfColor.fromHex('#F5F3FF'), regularFont, boldFont, primaryBlack),
            ]),
            pw.SizedBox(height: 5),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: pw.BoxDecoration(color: PdfColor.fromHex('#FFF7ED'), borderRadius: pw.BorderRadius.circular(3)),
              child: pw.Text(
                'YouTube: @PerimeteCeilingmasters  |  Instagram: @premiumceilingmasters  |  Facebook: PCM Wayanad',
                style: pw.TextStyle(fontSize: 6.8, fontWeight: pw.FontWeight.bold, color: navy, font: boldFont),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
