import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../services/offline_firestore_guard.dart';
import '../../../services/pdf_utils/pdf_file_utils.dart';
import '../../../theme/app_theme.dart';
import 'pdf_preview_offline_card.dart';

class SafePdfPreviewBox extends StatefulWidget {
  final Uint8List? prebuiltBytes;
  final Future<Uint8List> Function()? asyncBuilder;
  final String fileName;

  const SafePdfPreviewBox({
    super.key,
    this.prebuiltBytes,
    this.asyncBuilder,
    required this.fileName,
  });

  @override
  State<SafePdfPreviewBox> createState() => _SafePdfPreviewBoxState();
}

class _SafePdfPreviewBoxState extends State<SafePdfPreviewBox> {
  late Future<Uint8List> _pdfFuture;
  Uint8List? _cachedBytes;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initFuture();
  }

  void _initFuture() {
    if (widget.prebuiltBytes != null) {
      _cachedBytes = widget.prebuiltBytes;
      _pdfFuture = Future.value(widget.prebuiltBytes);
    } else if (widget.asyncBuilder != null) {
      _pdfFuture = widget.asyncBuilder!()
          .timeout(const Duration(seconds: 12))
          .then((bytes) {
        _cachedBytes = bytes;
        return bytes;
      }).catchError((_) {
        if (mounted) setState(() => _hasError = true);
        return Uint8List(0);
      });
    } else {
      _pdfFuture = Future.value(Uint8List(0));
    }
  }

  // Bound tear-off keeps identity fixed so parent rebuilds/scrolls never re-rasterize PDFs.
  Future<Uint8List> _stableBuild(PdfPageFormat _) => _pdfFuture;

  Future<void> _downloadOrShare() async {
    final bytes = _cachedBytes ?? await _pdfFuture;
    if (bytes.isEmpty) return;
    await Printing.sharePdf(bytes: bytes, filename: widget.fileName);
  }

  Future<void> _saveToDevice() async {
    final bytes = _cachedBytes ?? await _pdfFuture;
    if (bytes.isEmpty) return;
    await PdfFileUtils.saveToSystem(bytes, widget.fileName);
  }

  Widget _offlineCard() => PdfPreviewOfflineCard(
        onShare: _downloadOrShare,
        onSave: _saveToDevice,
        onRetry: () => setState(() {
          _hasError = false;
          _initFuture();
        }),
      );

  @override
  Widget build(BuildContext context) {
    // Web pdf.js worker fetches unpkg.com; skip PdfPreview when browser is offline to stop 404/ERR spam.
    if (_hasError || (kIsWeb && !OfflineFirestoreGuard.isOnline)) return _offlineCard();
    return PdfPreview(
      build: _stableBuild,
      allowPrinting: true,
      allowSharing: true,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      shouldRepaint: false,
      pdfFileName: widget.fileName,
      onError: (_, __) => _offlineCard(),
      loadingWidget: const Center(child: CircularProgressIndicator(color: AppColors.primaryButton)),
    );
  }
}
