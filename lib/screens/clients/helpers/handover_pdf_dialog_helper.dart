import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../models/client_model.dart';
import '../../../services/pdf_utils/handover_pdf_builder.dart';
import '../../../theme/app_theme.dart';

class HandoverPdfDialogHelper {
  static Future<void> showHandoverPdfDialog(BuildContext context, {required Client client, double extraWorkTotal = 0.0}) async {
    final messenger = ScaffoldMessenger.of(context);
    Uint8List? pdfBytes;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${client.clientName} • Handover PDF', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border)),
        content: SizedBox(
          width: 450,
          height: 420,
          child: FutureBuilder<Uint8List>(
            future: HandoverPdfBuilder.buildPdf(client: client, extraWorkTotal: extraWorkTotal),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.border));
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return const Center(child: Text('Error generating Handover PDF.', style: TextStyle(color: Colors.red)));
              }
              pdfBytes = snapshot.data!;
              return PdfPreview(
                build: (format) => pdfBytes!,
                allowPrinting: true,
                allowSharing: true,
                canChangeOrientation: false,
                canChangePageFormat: false,
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white),
            onPressed: () async {
              if (pdfBytes != null) {
                try {
                  await Printing.sharePdf(bytes: pdfBytes!, filename: 'Handover_Certificate_${client.unitNumber}.pdf');
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text('Error sharing PDF: $e')));
                }
              }
            },
            icon: const Icon(Icons.share, size: 16),
            label: const Text('SHARE CERTIFICATE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
