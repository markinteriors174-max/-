import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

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
