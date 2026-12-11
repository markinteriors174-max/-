import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../services/pcm_photo_branding_service.dart';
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

  static void drawMetadataFooter(Canvas canvas, double w, double h, {required String roomName, required double width, required double length, required String unitLabel, double rate = 0, required double amount, required String clientName, required String boardName, List<GalleryRoomDesignLine> designs = const [], required PcmPhotoBrandingData branding}) {
    final designText = designs.isNotEmpty ? designs.map((d) => d.detail.isNotEmpty ? '${d.displayTag} (${d.detail})' : d.displayTag).join('  +  ') : '';
    final socialLines = [
      if (branding.youtubeEnabled && branding.youtubeUrl.isNotEmpty) 'YouTube: ${branding.youtubeUrl}',
      if (branding.facebookEnabled && branding.facebookUrl.isNotEmpty) 'Facebook: ${branding.facebookUrl}',
      if (branding.instagramEnabled && branding.instagramUrl.isNotEmpty) 'Instagram: ${branding.instagramUrl}',
    ];
    final double barH = 108 + (designText.isNotEmpty ? 24 : 0) + (clientName.isNotEmpty ? 18 : 0) + socialLines.length * 16;
    canvas.drawRect(Rect.fromLTWH(0, h - barH, w, barH), Paint()..color = const Color(0xDF0D0D0D));
    const double qrSize = 86.0;
    final double textMaxW = w - qrSize - 46;
    double y = h - barH + 9;
    _paintLine(canvas, roomName.isNotEmpty ? roomName : 'Gallery Photo', 16, y, textMaxW, const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold));
    y += 24;
    if (designText.isNotEmpty) { _paintLine(canvas, 'Works: $designText', 16, y, textMaxW, const TextStyle(color: Color(0xFF80CBC4), fontSize: 14.5, fontWeight: FontWeight.w800)); y += 22; }
    final areaUnit = unitLabel == 'ft' ? 'sq.ft' : 'm²';
    final dims = (width > 0 && length > 0) ? 'W: ${width.toStringAsFixed(2)} $unitLabel × L: ${length.toStringAsFixed(2)} $unitLabel (${(width * length).toStringAsFixed(2)} $areaUnit)' : '';
    final rateStr = rate > 0 ? 'Rate: ₹${rate % 1 == 0 ? rate.toStringAsFixed(0) : rate.toStringAsFixed(2)}' : '';
    final price = amount > 0 ? 'Total: ₹${CalculatorUtils.formatIndianCurrency(amount)}' : '';
    final details = [if (dims.isNotEmpty) dims, if (rateStr.isNotEmpty) rateStr, if (price.isNotEmpty) price, if (boardName.isNotEmpty) 'Board: $boardName'].join('  •  ');
    if (details.isNotEmpty) { _paintLine(canvas, details, 16, y, textMaxW, const TextStyle(color: Color(0xFFFFCA28), fontSize: 14.5, fontWeight: FontWeight.w800)); y += 20; }
    if (clientName.isNotEmpty) { _paintLine(canvas, 'Client: $clientName', 16, y, textMaxW, const TextStyle(color: Color(0xFFE0E0E0), fontSize: 13, fontWeight: FontWeight.w500)); y += 17; }
    _paintLine(canvas, 'Phone: ${branding.phoneNumber}', 16, y, textMaxW, const TextStyle(color: Color(0xFFFDE68A), fontSize: 13, fontWeight: FontWeight.w800));
    y += 17;
    for (final line in socialLines) {
      _paintLine(canvas, line, 16, y, textMaxW, const TextStyle(color: Color(0xFF93C5FD), fontSize: 11, fontWeight: FontWeight.w600), maxLines: 2);
      y += 15;
    }
    _paintQrBox(canvas, w - qrSize - 16, h - qrSize - 14, qrSize, branding.qrPayload);
  }

  static void _paintQrBox(Canvas canvas, double x, double y, double size, String payload) {
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 5, y - 5, size + 10, size + 10), const Radius.circular(8)), Paint()..color = Colors.white);
    canvas.save();
    canvas.translate(x, y);
    QrPainter(data: payload, version: QrVersions.auto, gapless: true).paint(canvas, Size(size, size));
    canvas.restore();
  }

  static void _paintLine(Canvas canvas, String text, double x, double y, double maxW, TextStyle style, {int maxLines = 1}) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, maxLines: maxLines, ellipsis: '...')..layout(maxWidth: maxW);
    tp.paint(canvas, Offset(x, y));
  }
}
