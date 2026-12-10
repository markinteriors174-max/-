import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../utils/calculator_utils.dart';
import 'gallery_room_design_line.dart';

class GalleryExportPainterHelper {
  static void drawUndergroundWatermark(Canvas canvas, double w, double h) {
    final tp = TextPainter(text: const TextSpan(text: 'PCM WAYANAD', style: TextStyle(color: Color(0x14FFFFFF), fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 3)), textDirection: TextDirection.ltr)..layout();
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-math.pi / 7);
    for (double y = -h; y < h; y += tp.height + 70) {
      for (double x = -w; x < w; x += tp.width + 80) { tp.paint(canvas, Offset(x, y)); }
    }
    canvas.restore();
  }

  static void drawCornerLogo(Canvas canvas, double w, ui.Image? logo) {
    if (logo != null) {
      const lw = 64.0;
      final lh = lw * logo.height / math.max(1, logo.width);
      canvas.saveLayer(Rect.fromLTWH(w - lw - 18, 16, lw, lh), Paint()..color = const Color(0xD8FFFFFF));
      canvas.drawImageRect(logo, Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()), Rect.fromLTWH(w - lw - 18, 16, lw, lh), Paint());
      canvas.restore();
      return;
    }
    final tp = TextPainter(text: const TextSpan(text: 'PCM', style: TextStyle(color: Color(0xFFFFD54F), fontSize: 20, fontWeight: FontWeight.w900)), textDirection: TextDirection.ltr)..layout();
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w - tp.width - 34, 16, tp.width + 20, tp.height + 12), const Radius.circular(8)), Paint()..color = const Color(0x99000000));
    tp.paint(canvas, Offset(w - tp.width - 24, 22));
  }

  static void drawMetadataFooter(Canvas canvas, double w, double h, {required String roomName, required double width, required double length, required String unitLabel, required double amount, required String clientName, required String boardName, List<GalleryRoomDesignLine> designs = const []}) {
    final designText = designs.isNotEmpty ? designs.map((d) => d.detail.isNotEmpty ? '${d.label} (${d.detail})' : d.label).join('  +  ') : '';
    final double barH = 78 + (designText.isNotEmpty ? 28 : 0) + (clientName.isNotEmpty ? 20 : 0);
    canvas.drawRect(Rect.fromLTWH(0, h - barH, w, barH), Paint()..color = const Color(0xD60D0D0D));
    double y = h - barH + 10;
    _paintLine(canvas, roomName.isNotEmpty ? roomName : 'Gallery Photo', 16, y, w - 32, const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold));
    y += 28;
    if (designText.isNotEmpty) {
      _paintLine(canvas, 'Works: $designText', 16, y, w - 32, const TextStyle(color: Color(0xFF80CBC4), fontSize: 16, fontWeight: FontWeight.w800));
      y += 26;
    }
    final dims = (width > 0 && length > 0) ? 'W: ${width.toStringAsFixed(2)} $unitLabel × L: ${length.toStringAsFixed(2)} $unitLabel' : '';
    final price = amount > 0 ? 'Total: ₹${CalculatorUtils.formatIndianCurrency(amount)}' : '';
    final details = [if (dims.isNotEmpty) dims, if (price.isNotEmpty) price, if (boardName.isNotEmpty) 'Board: $boardName'].join('  •  ');
    if (details.isNotEmpty) {
      _paintLine(canvas, details, 16, y, w - 32, const TextStyle(color: Color(0xFFFFCA28), fontSize: 17, fontWeight: FontWeight.w800));
      y += 24;
    }
    if (clientName.isNotEmpty) _paintLine(canvas, 'Client: $clientName', 16, y, w - 32, const TextStyle(color: Color(0xFFE0E0E0), fontSize: 14, fontWeight: FontWeight.w500));
  }

  static void _paintLine(Canvas canvas, String text, double x, double y, double maxW, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, maxLines: 1, ellipsis: '...')..layout(maxWidth: maxW);
    tp.paint(canvas, Offset(x, y));
  }
}
