import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../services/pdf_utils/pdf_asset_cache_helper.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';

class GalleryWatermarkOverlay extends StatefulWidget {
  final bool compact;
  final bool showQrContact;
  const GalleryWatermarkOverlay({super.key, this.compact = false, this.showQrContact = false});

  @override
  State<GalleryWatermarkOverlay> createState() => _GalleryWatermarkOverlayState();
}

class _GalleryWatermarkOverlayState extends State<GalleryWatermarkOverlay> {
  static const List<String> _pcmCandidates = [
    'assets/images/pcm_logo.png',
    'assets/images/logo.png',
    'assets/images/app_logo.png',
    'assets/logo.png',
  ];
  String? _pcmLogoPath;

  @override
  void initState() {
    super.initState();
    PdfAssetCacheHelper.resolveExistingAssetPath(_pcmCandidates).then((path) {
      if (mounted && path != null) setState(() => _pcmLogoPath = path);
    });
  }

  Widget _pcmFallbackBadge() => Container(
        padding: EdgeInsets.symmetric(horizontal: widget.compact ? 6 : 8, vertical: widget.compact ? 3 : 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.36),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.amber.withValues(alpha: 0.55), width: 0.8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.layers_rounded, color: Colors.amber.shade300, size: widget.compact ? 11 : 13),
          const SizedBox(width: 4),
          Text('PCM', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: widget.compact ? 8 : 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(builder: (_, box) {
        final canQr = widget.showQrContact && box.maxWidth >= 130 && box.maxHeight >= 110;
        return Stack(fit: StackFit.expand, children: [
          CustomPaint(painter: PcmUndergroundPainter(compact: widget.compact)),
          Positioned(
            top: widget.compact ? 6 : 12,
            right: widget.compact ? 6 : 12,
            child: _pcmLogoPath != null
                ? Opacity(opacity: 0.82, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset(_pcmLogoPath!, height: widget.compact ? 22 : 34, fit: BoxFit.contain, errorBuilder: (_, __, ___) => _pcmFallbackBadge())))
                : _pcmFallbackBadge(),
          ),
          if (canQr)
            Positioned(
              left: 6, right: 6, bottom: 6,
              child: PcmPhotoQrContactStrip(compact: widget.compact || box.maxWidth < 260, ultraCompact: box.maxWidth < 190),
            ),
        ]);
      }),
    );
  }
}

class PcmUndergroundPainter extends CustomPainter {
  final bool compact;
  PcmUndergroundPainter({required this.compact});

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(text: 'PCM WAYANAD', style: TextStyle(color: Colors.white.withValues(alpha: 0.065), fontSize: compact ? 10 : 14, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
      textDirection: TextDirection.ltr,
    )..layout();
    final stepX = tp.width + (compact ? 26 : 44), stepY = tp.height + (compact ? 24 : 38);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 7);
    for (double y = -size.height; y < size.height; y += stepY) {
      for (double x = -size.width; x < size.width; x += stepX) { tp.paint(canvas, Offset(x, y)); }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PcmUndergroundPainter old) => old.compact != compact;
}
