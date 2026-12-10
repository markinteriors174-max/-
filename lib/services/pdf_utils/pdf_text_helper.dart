import 'package:pdf/widgets.dart' as pw;
import 'pdf_image_helper.dart';

class PdfTextHelper {
  static final RegExp _mlParenGroup = RegExp(r'\s*\([^)]*[\u0D00-\u0D7F][^)]*\)');
  static final RegExp _mlRange = RegExp(r'[\u0D00-\u0D7F]+');
  static final RegExp _unsupportedControls = RegExp(r'[\u200B\uFE00-\uFE0F\uFFFD]');

  static pw.ThemeData buildTheme(LoadedFonts fonts) {
    return pw.ThemeData.withFont(
      base: fonts.regular,
      bold: fonts.bold,
      italic: fonts.regular,
      boldItalic: fonts.bold,
      fontFallback: fonts.regularFallback,
    );
  }

  /// Removes Malayalam suffixes (such as "(തുരുമ്പ് പിടിക്കാത്തത്)") from English spec bullets.
  static String cleanEnglishSpec(
    String? raw, {
    required String fallback,
    LoadedFonts? fonts,
  }) {
    var text = (raw ?? '').trim();
    text = text.replaceAll(_mlParenGroup, '').replaceAll(_mlRange, '');
    text = text.replaceAll(_unsupportedControls, '').replaceAll('✓', '');
    text = text.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    if (text.isEmpty) text = fallback;
    return fonts != null ? _normalizeNonAscii(text, fonts: fonts) : text;
  }

  /// Normalizes Chillu sequences and removes glyphs unsupported by active PDF fonts.
  static String sanitizePdfText(String raw, {required LoadedFonts fonts}) {
    var text = raw
        .replaceAll('\u0D23\u0D4D\u200D', '\u0D7A')
        .replaceAll('\u0D28\u0D4D\u200D', '\u0D7B')
        .replaceAll('\u0D30\u0D4D\u200D', '\u0D7C')
        .replaceAll('\u0D32\u0D4D\u200D', '\u0D7D')
        .replaceAll('\u0D33\u0D4D\u200D', '\u0D7E')
        .replaceAll(_unsupportedControls, '')
        .replaceAll('✓', 'OK');

    if (!fonts.hasMalayalam) {
      text = _mlRange.allMatches(text).isEmpty ? text : _transliterateMalayalam(text);
    }
    return _normalizeNonAscii(text, fonts: fonts).trim();
  }

  static String _normalizeNonAscii(String text, {required LoadedFonts fonts}) {
    final isHelvetica = fonts.regular.fontName.toLowerCase().contains('helvetica');
    if (!isHelvetica) return text;
    return text
        .replaceAll('₹', 'Rs. ')
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('•', '-')
        .replaceAll('×', 'x')
        .replaceAll('²', '2')
        .replaceAll(RegExp(r'[^\x20-\x7E\n\r\t]'), '');
  }

  static String _transliterateMalayalam(String input) {
    const map = <int, String>{
      0x0D05: 'a', 0x0D06: 'aa', 0x0D07: 'i', 0x0D08: 'ee', 0x0D09: 'u',
      0x0D0A: 'oo', 0x0D0E: 'e', 0x0D0F: 'e', 0x0D12: 'o', 0x0D13: 'o',
      0x0D15: 'k', 0x0D16: 'kh', 0x0D17: 'g', 0x0D19: 'ng', 0x0D1A: 'ch',
      0x0D1C: 'j', 0x0D1E: 'nj', 0x0D1F: 't', 0x0D21: 'd', 0x0D23: 'n',
      0x0D24: 'th', 0x0D26: 'd', 0x0D28: 'n', 0x0D2A: 'p', 0x0D2C: 'b',
      0x0D2D: 'bh', 0x0D2E: 'm', 0x0D2F: 'y', 0x0D30: 'r', 0x0D31: 'r',
      0x0D32: 'l', 0x0D33: 'l', 0x0D34: 'zh', 0x0D35: 'v', 0x0D36: 'sh',
      0x0D37: 'sh', 0x0D38: 's', 0x0D39: 'h', 0x0D3E: 'a', 0x0D3F: 'i',
      0x0D40: 'ee', 0x0D41: 'u', 0x0D42: 'oo', 0x0D46: 'e', 0x0D47: 'e',
      0x0D48: 'ai', 0x0D4A: 'o', 0x0D4B: 'o', 0x0D4D: '', 0x0D7A: 'n',
      0x0D7B: 'n', 0x0D7C: 'r', 0x0D7D: 'l', 0x0D7E: 'l', 0x0D02: 'm',
    };
    final sb = StringBuffer();
    for (final r in input.runes) {
      if (r >= 0x0D00 && r <= 0x0D7F) {
        sb.write(map[r] ?? '');
      } else if (r != 0x200C && r != 0x200D) {
        sb.writeCharCode(r);
      }
    }
    return sb.toString();
  }
}
