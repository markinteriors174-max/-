import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'widgets/safe_pdf_preview_box.dart';

class PdfPreviewScreen extends StatelessWidget {
  final Uint8List? pdfBytes;
  final Future<Uint8List> Function()? asyncBuilder;
  final String fileName;
  final String title;

  const PdfPreviewScreen({
    super.key,
    this.pdfBytes,
    this.asyncBuilder,
    required this.fileName,
    this.title = 'QUOTATION PREVIEW',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white, fontSize: 16),
        ),
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafePdfPreviewBox(
        prebuiltBytes: pdfBytes,
        asyncBuilder: asyncBuilder,
        fileName: fileName,
      ),
    );
  }
}
