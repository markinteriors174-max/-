import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../../services/offline_firestore_guard.dart';
import '../../../services/pcm_photo_branding_service.dart';
import '../../../services/pdf_utils/pdf_asset_cache_helper.dart';
import 'gallery_export_painter_helper.dart';
import 'gallery_room_design_line.dart';

class GalleryImageExporter {
  static Future<ui.Image?> _decodeBytes(Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) return null;
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      return (await codec.getNextFrame()).image;
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List?> _loadSourceBytes(String source) async {
    if (source.startsWith('data:image')) {
      final idx = source.indexOf(',');
      if (idx != -1) return base64Decode(source.substring(idx + 1));
    }
    if (source.startsWith('assets/')) {
      final path = await PdfAssetCacheHelper.resolveExistingAssetPath([source]);
      if (path != null) return (await rootBundle.load(path)).buffer.asUint8List();
    }
    if ((source.startsWith('http://') || source.startsWith('https://')) && OfflineFirestoreGuard.shouldAttemptCloud()) {
      try {
        final resp = await http.get(Uri.parse(source)).timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) return resp.bodyBytes;
      } catch (_) {}
    }
    return null;
  }

  static Future<Uint8List> renderAnnotatedPng({
    required String source,
    required String roomName,
    required double width,
    required double length,
    required String unitLabel,
    double rate = 0,
    required double amount,
    String clientName = '',
    String boardName = '',
    List<GalleryRoomDesignLine> designs = const [],
  }) async {
    final branding = await PcmPhotoBrandingService.ensureLoaded();
    final photo = await _decodeBytes(await _loadSourceBytes(source));
    final pcmPath = await PdfAssetCacheHelper.resolveExistingAssetPath(['assets/images/pcm_logo.png', 'assets/images/logo.png']);
    final pcmLogo = pcmPath == null ? null : await _decodeBytes((await rootBundle.load(pcmPath)).buffer.asUint8List());
    final double w = photo == null ? 900 : math.min(1200, math.max(800, photo.width)).toDouble();
    final double h = photo == null ? 650 : math.max(420.0, w * photo.height / math.max(1, photo.width));
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec, Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF1F1914));
    if (photo != null) {
      canvas.drawImageRect(photo, Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()), Rect.fromLTWH(0, 0, w, h), Paint());
    }
    GalleryExportPainterHelper.drawUndergroundWatermark(canvas, w, h);
    GalleryExportPainterHelper.drawCornerLogo(canvas, w, pcmLogo);
    GalleryExportPainterHelper.drawMetadataFooter(canvas, w, h, roomName: roomName, width: width, length: length, unitLabel: unitLabel, rate: rate, amount: amount, clientName: clientName, boardName: boardName, designs: designs, branding: branding);
    final outImg = await rec.endRecording().toImage(w.round(), h.round());
    final data = await outImg.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List() ?? Uint8List(0);
  }
}
