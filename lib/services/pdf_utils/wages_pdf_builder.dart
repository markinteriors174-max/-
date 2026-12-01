import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../models/client_model.dart';
import '../../../utils/calculator_utils.dart';
import '../../screens/clients/helpers/site_wages_dialog_helper.dart';

class WagesPdfBuilder {
  static Future<Uint8List> generateWeeklyWagePdf({
    required Client client,
    required String saturdayDate,
    required List<SiteWageEntry> items,
    double availableCash = 0.0,
  }) async {
    final pdf = pw.Document();

    final double totalGross = items.fold(0.0, (s, i) => s + i.grossWage);
    final double totalAdv = items.fold(0.0, (s, i) => s + i.advanceAmount);
    final double totalNet = items.fold(0.0, (s, i) => s + i.netPayable);
    final double remainingCash = availableCash > 0 ? (availableCash - totalNet) : 0.0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Banner
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFF0F172A),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('PCM WAYANAD -- WEEKLY WAGE BILL', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                        pw.SizedBox(height: 2),
                        pw.Text('Saturday Evening Wage Roster & Ledger', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey400)),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(
                        color: const PdfColor.fromInt(0xFFD97706),
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text('SATURDAY: $saturdayDate', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),

              // Site & Client Details Box
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFFF8FAFC),
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Site: ${client.clientName} (${client.unitNumber})', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Location: ${client.siteLocation}', style: const pw.TextStyle(fontSize: 9.5)),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              pw.Text('WORKER WAGE BREAKDOWN:', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),

              // Table Headers
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                color: const PdfColor.fromInt(0xFFE2E8F0),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 3, child: pw.Text('WORKER / TEAM', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('HEADCOUNT / DAYS', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('RATE (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('GROSS (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('ADVANCE (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('NET PAYABLE (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                  ],
                ),
              ),

              // Table Body
              ...items.map((item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(flex: 3, child: pw.Text(item.workerName, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                      pw.Expanded(flex: 2, child: pw.Text('${item.workerCount} Wk x ${item.daysWorked} Dys', style: const pw.TextStyle(fontSize: 8))),
                      pw.Expanded(flex: 2, child: pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(item.wagePerWorker)}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Expanded(flex: 2, child: pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(item.grossWage)}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Expanded(flex: 2, child: pw.Text(item.advanceAmount > 0 ? '-Rs.${CalculatorUtils.formatIndianCurrency(item.advanceAmount)}' : 'Rs.0', style: const pw.TextStyle(fontSize: 8, color: PdfColors.red900))),
                      pw.Expanded(flex: 2, child: pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(item.netPayable)}', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900))),
                    ],
                  ),
                );
              }),

              pw.Spacer(),

              // Bottom Weekly Summary Card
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
                    if (availableCash > 0) ...[
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Available Wage Cash / Budget (കയ്യിലുള്ള തുക):', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                          pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(availableCash)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                        ],
                      ),
                      pw.SizedBox(height: 3),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Amount Paid to Workers (കൊടുത്ത തുക):', style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.green900)),
                          pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(totalNet)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                        ],
                      ),
                      pw.SizedBox(height: 3),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Remaining Cash Balance (ബാക്കി തുക):', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: remainingCash >= 0 ? PdfColors.teal900 : PdfColors.red900)),
                          pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(remainingCash)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: remainingCash >= 0 ? PdfColors.teal900 : PdfColors.red900)),
                        ],
                      ),
                      pw.Divider(height: 8),
                    ],
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Gross Weekly Wages:', style: const pw.TextStyle(fontSize: 9.5)),
                        pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(totalGross)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    if (totalAdv > 0) ...[
                      pw.SizedBox(height: 3),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Total Advances Deducted:', style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.red900)),
                          pw.Text('-Rs.${CalculatorUtils.formatIndianCurrency(totalAdv)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                        ],
                      ),
                    ],
                    pw.Divider(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('TOTAL WEEKLY NET PAYABLE:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFFB45309))),
                        pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(totalNet)}', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                      ],
                    ),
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

  static Future<Uint8List> generatePerWorkerPdf({
    required Client client,
    required String workerName,
    required List<SiteWageEntry> workerEntries,
  }) async {
    final pdf = pw.Document();

    final double totalGross = workerEntries.fold(0.0, (s, i) => s + i.grossWage);
    final double totalAdv = workerEntries.fold(0.0, (s, i) => s + i.advanceAmount);
    final double totalNet = workerEntries.fold(0.0, (s, i) => s + i.netPayable);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Banner
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFF1E40AF),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('PCM WAYANAD -- INDIVIDUAL WORKER STATEMENT', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                        pw.SizedBox(height: 2),
                        pw.Text('Worker Wage & Advance Statement Sheet', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey300)),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(workerName, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF1E40AF))),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),

              // Site & Client Details Box
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFFF8FAFC),
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Site: ${client.clientName} (${client.unitNumber})', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Location: ${client.siteLocation}', style: const pw.TextStyle(fontSize: 9.5)),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              pw.Text('ATTENDANCE & WAGE RECORD LOG:', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),

              // Table Headers
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                color: const PdfColor.fromInt(0xFFE2E8F0),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 2, child: pw.Text('DATE & DAY', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('STATUS (പണി)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('DAILY RATE (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('GROSS (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('ADVANCE (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 2, child: pw.Text('NET PAYABLE (Rs.)', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold))),
                  ],
                ),
              ),

              // Table Body
              ...workerEntries.map((item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(flex: 2, child: pw.Text('${item.date}\n${item.dayName}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Expanded(flex: 2, child: pw.Text(item.attendanceDisplayLabel, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold))),
                      pw.Expanded(flex: 2, child: pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(item.wagePerWorker)}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Expanded(flex: 2, child: pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(item.grossWage)}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Expanded(flex: 2, child: pw.Text(item.advanceAmount > 0 ? '-Rs.${CalculatorUtils.formatIndianCurrency(item.advanceAmount)}' : 'Rs.0', style: const pw.TextStyle(fontSize: 8, color: PdfColors.red900))),
                      pw.Expanded(flex: 2, child: pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(item.netPayable)}', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900))),
                    ],
                  ),
                );
              }),

              pw.Spacer(),

              // Bottom Net Payable Summary Card
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFFDCFCE7),
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: const PdfColor.fromInt(0xFF16A34A)),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Total Gross Earned:', style: const pw.TextStyle(fontSize: 9.5)),
                        pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(totalGross)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    if (totalAdv > 0) ...[
                      pw.SizedBox(height: 3),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Total Advances Deductions:', style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.red900)),
                          pw.Text('-Rs.${CalculatorUtils.formatIndianCurrency(totalAdv)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                        ],
                      ),
                    ],
                    pw.Divider(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('FINAL NET PAYABLE TO WORKER (കിട്ടുന്ന തുക):', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF15803D))),
                        pw.Text('Rs.${CalculatorUtils.formatIndianCurrency(totalNet)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                      ],
                    ),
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
