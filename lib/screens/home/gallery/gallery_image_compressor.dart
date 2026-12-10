import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';

class GalleryImageCompressor {
  static const int _fastPassBytes = 160 * 1024;
  static const int _targetMaxBytes = 240 * 1024;

  static String detectMime(Uint8List b) {
    if (b.length >= 4 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return 'image/png';
    if (b.length >= 2 && b[0] == 0xFF && b[1] == 0xD8) return 'image/jpeg';
    if (b.length >= 12 && b[0] == 0x52 && b[1] == 0x49 && b[8] == 0x57 && b[9] == 0x45) return 'image/webp';
    return 'image/png';
  }

  static Future<String> compressToDataUri(Uint8List rawBytes) async {
    final mime = detectMime(rawBytes);
    if (rawBytes.length <= _fastPassBytes) {
      return 'data:$mime;base64,${base64Encode(rawBytes)}';
    }
    try {
      final codec = await ui.instantiateImageCodec(rawBytes);
      final src = (await codec.getNextFrame()).image;
      Uint8List best = rawBytes;
      for (final maxSide in const [720.0, 540.0, 400.0, 300.0, 220.0]) {
        final scale = math.min(1.0, maxSide / math.max(1, math.max(src.width, src.height)));
        final w = math.max(1, (src.width * scale).round());
        final h = math.max(1, (src.height * scale).round());
        final rec = ui.PictureRecorder();
        final canvas = Canvas(rec, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
        canvas.drawImageRect(src, Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble()), Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..filterQuality = FilterQuality.medium);
        final outImg = await rec.endRecording().toImage(w, h);
        final bd = await outImg.toByteData(format: ui.ImageByteFormat.png);
        if (bd != null) {
          final bytes = bd.buffer.asUint8List();
          if (bytes.length < best.length) best = bytes;
          if (bytes.length <= _targetMaxBytes) {
            return 'data:image/png;base64,${base64Encode(bytes)}';
          }
        }
      }
      return 'data:${detectMime(best)};base64,${base64Encode(best)}';
    } catch (_) {
      return 'data:$mime;base64,${base64Encode(rawBytes)}';
    }
  }

  static Future<String> compressDataUriString(String source) async {
    if (!source.startsWith('data:image')) return source;
    final idx = source.indexOf(',');
    if (idx == -1) return source;
    try {
      final raw = base64Decode(source.substring(idx + 1));
      if (raw.length <= _targetMaxBytes) return source;
      return await compressToDataUri(raw);
    } catch (_) {
      return source;
    }
  }
}
