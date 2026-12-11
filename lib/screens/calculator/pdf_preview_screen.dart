import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'widgets/advance_stage_editor_bar.dart';
import 'widgets/safe_pdf_preview_box.dart';

class PdfPreviewScreen extends StatefulWidget {
  final Uint8List? pdfBytes;
  final Future<Uint8List> Function()? asyncBuilder;
  final Future<Uint8List> Function(double? customAdvance)? onRebuildWithAdvance;
  final double? initialCustomAdvance;
  final String fileName;
  final String title;

  const PdfPreviewScreen({
    super.key,
    this.pdfBytes,
    this.asyncBuilder,
    this.onRebuildWithAdvance,
    this.initialCustomAdvance,
    required this.fileName,
    this.title = 'QUOTATION PREVIEW',
  });

  @override
  State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
  Uint8List? _overrideBytes;
  double? _customAdvance;
  int _rebuildToken = 0;

  @override
  void initState() {
    super.initState();
    _overrideBytes = widget.pdfBytes;
    _customAdvance = widget.initialCustomAdvance;
  }

  Future<void> _applyAdvance(double? custom) async {
    if (widget.onRebuildWithAdvance == null) return;
    final bytes = await widget.onRebuildWithAdvance!(custom);
    if (mounted) {
      setState(() {
        _customAdvance = custom;
        _overrideBytes = bytes;
        _rebuildToken++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white, fontSize: 16)),
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(children: [
        if (widget.onRebuildWithAdvance != null)
          AdvanceStageEditorBar(initialCustomAdvance: _customAdvance, onApplyAdvance: _applyAdvance),
        Expanded(
          child: SafePdfPreviewBox(
            key: ValueKey(_rebuildToken),
            prebuiltBytes: _overrideBytes,
            asyncBuilder: _overrideBytes == null ? widget.asyncBuilder : null,
            fileName: widget.fileName,
          ),
        ),
      ]),
    );
  }
}
