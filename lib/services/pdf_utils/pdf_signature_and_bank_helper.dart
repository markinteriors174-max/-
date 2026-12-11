import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../company_bank_settings_service.dart';
import '../safe_preferences.dart';

class PdfSignatureAndBankHelper {
  static Future<pw.MemoryImage?> loadSavedSignature() async {
    try {
      final prefs = await SafePreferences.getInstance();
      final raw = (prefs?.getString('signature_path') ?? '').trim();
      if (raw.startsWith('data:image') && raw.contains(',')) {
        final b64 = raw.split(',').last.trim();
        final bytes = base64Decode(b64);
        if (bytes.isNotEmpty) return pw.MemoryImage(bytes);
      }
    } catch (_) {}
    return null;
  }

  static pw.Widget buildBankDetailsBox(
    CompanyBankDetails bank,
    pw.Font regularFont,
    pw.Font boldFont,
    PdfColor accent,
    PdfColor primaryBlack,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F8FAFC'),
        border: pw.Border.all(color: accent, width: 0.8),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text('BANK DETAILS', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: accent, font: boldFont)),
          pw.SizedBox(height: 2),
          pw.Text('${bank.accountName} • ${bank.bankName}', style: pw.TextStyle(fontSize: 7, color: primaryBlack, font: regularFont)),
          pw.Text('${bank.accountNumber} • ${bank.ifsc}', style: pw.TextStyle(fontSize: 7, color: primaryBlack, font: regularFont)),
          pw.Text('UPI: ${bank.upiId}', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: accent, font: boldFont)),
        ],
      ),
    );
  }
}
