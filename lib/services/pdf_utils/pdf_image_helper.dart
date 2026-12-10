import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class LoadedFonts {
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font malayalam;
  final pw.Font malayalamBold;
  final pw.Font emoji;
  final bool hasMalayalam;

  LoadedFonts({
    required this.regular,
    required this.bold,
    required this.malayalam,
    required this.malayalamBold,
    required this.emoji,
    required this.hasMalayalam,
  });

  List<pw.Font> get regularFallback => [malayalam, malayalamBold, emoji];
  List<pw.Font> get boldFallback => [malayalamBold, malayalam, emoji];
}

class RoomColorSpec {
  final PdfColor bgTint;
  final PdfColor border;
  final PdfColor accent;
  final PdfColor primary;

  const RoomColorSpec({
    required this.bgTint,
    required this.border,
    required this.accent,
    required this.primary,
  });
}

class PdfImageHelper {
  static Future<pw.Font?> _loadTtf(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      if (data.lengthInBytes > 0) return pw.Font.ttf(data);
    } catch (_) {}
    return null;
  }

  static Future<pw.Font> _resolveFont(
    String assetPath,
    Future<pw.Font> Function() networkLoader,
    pw.Font fallback,
  ) async {
    final bundled = await _loadTtf(assetPath);
    if (bundled != null) return bundled;
    try {
      return await networkLoader().timeout(const Duration(seconds: 3));
    } catch (_) {
      return fallback;
    }
  }

  static Future<LoadedFonts> loadFonts() async {
    final regular = await _resolveFont(
      'assets/fonts/NotoSans-Regular.ttf',
      PdfGoogleFonts.notoSansRegular,
      pw.Font.helvetica(),
    );
    final bold = await _resolveFont(
      'assets/fonts/NotoSans-Bold.ttf',
      PdfGoogleFonts.notoSansBold,
      pw.Font.helveticaBold(),
    );

    final bundledMl = await _loadTtf('assets/fonts/NotoSansMalayalam-Regular.ttf');
    pw.Font? resolvedMl = bundledMl;
    resolvedMl ??= await _tryNetworkFont(PdfGoogleFonts.notoSansMalayalamRegular);
    final hasMalayalam = resolvedMl != null;

    final malayalam = resolvedMl ?? regular;
    final malayalamBold = (await _loadTtf('assets/fonts/NotoSansMalayalam-Bold.ttf')) ??
        await _tryNetworkFont(PdfGoogleFonts.notoSansMalayalamBold) ??
        malayalam;
    final emoji = regular;

    return LoadedFonts(
      regular: regular,
      bold: bold,
      malayalam: malayalam,
      malayalamBold: malayalamBold,
      emoji: emoji,
      hasMalayalam: hasMalayalam,
    );
  }

  static Future<pw.Font?> _tryNetworkFont(Future<pw.Font> Function() loader) async {
    try {
      return await loader().timeout(const Duration(seconds: 3));
    } catch (_) {
      return null;
    }
  }

  static Future<pw.MemoryImage?> loadLogo() => loadAssetImage('assets/images/logo.png');

  static Future<pw.MemoryImage?> loadAssetImage(String path) async {
    try {
      final bytes = await rootBundle.load(path);
      return pw.MemoryImage(bytes.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}
