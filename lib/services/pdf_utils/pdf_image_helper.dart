import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'pdf_asset_cache_helper.dart';
import 'pdf_image_models.dart';
export 'pdf_image_models.dart';

class PdfImageHelper {
  static LoadedFonts? _cachedFonts;
  static Future<LoadedFonts>? _fontsFuture;
  static bool _networkFontFailed = false;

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
    if (_networkFontFailed) return fallback;
    try {
      return await networkLoader().timeout(const Duration(seconds: 3));
    } catch (_) {
      _networkFontFailed = true;
      return fallback;
    }
  }

  static Future<LoadedFonts> loadFonts() {
    if (_cachedFonts != null) return Future.value(_cachedFonts);
    return _fontsFuture ??= _loadFontsInternal();
  }

  static Future<LoadedFonts> _loadFontsInternal() async {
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
    final resolvedMl = bundledMl ?? await _tryNetworkFont(PdfGoogleFonts.notoSansMalayalamRegular);
    final hasMalayalam = resolvedMl != null;
    final malayalam = resolvedMl ?? regular;
    final malayalamBold = (await _loadTtf('assets/fonts/NotoSansMalayalam-Bold.ttf')) ??
        await _tryNetworkFont(PdfGoogleFonts.notoSansMalayalamBold) ??
        malayalam;

    return _cachedFonts = LoadedFonts(
      regular: regular,
      bold: bold,
      malayalam: malayalam,
      malayalamBold: malayalamBold,
      emoji: regular,
      hasMalayalam: hasMalayalam,
    );
  }

  static Future<pw.Font?> _tryNetworkFont(Future<pw.Font> Function() loader) async {
    if (_networkFontFailed) return null;
    try {
      return await loader().timeout(const Duration(seconds: 3));
    } catch (_) {
      _networkFontFailed = true;
      return null;
    }
  }

  static Future<pw.MemoryImage?> loadLogo() =>
      PdfAssetCacheHelper.loadMemoryImage('assets/images/logo.png', 'assets/images/pcm_logo.png');

  static Future<pw.MemoryImage?> loadAssetImage(String path) =>
      PdfAssetCacheHelper.loadMemoryImage(path);
}
