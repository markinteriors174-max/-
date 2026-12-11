import 'package:flutter/material.dart';
import '../screens/home/gallery/gallery_watermark_overlay.dart';
import 'pcm_photo_qr_contact_strip.dart';

/// Reusable overlay adding corner PCM badge, subtle underground PCM WAYANAD watermark,
/// and responsive QR + Phone + YT/FB/IG contact branding on Home & portal photos.
class BrandLogoOverlayWidget extends StatelessWidget {
  final Widget child;
  final Alignment logoAlignment;
  final double logoSize;
  final String brandText;
  final bool showBadge;
  final bool showQrStrip;

  const BrandLogoOverlayWidget({
    super.key,
    required this.child,
    this.logoAlignment = Alignment.topRight,
    this.logoSize = 18,
    this.brandText = 'PCM WAYANAD',
    this.showBadge = true,
    this.showQrStrip = true,
  });

  Widget _badge() => Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xCC000000), Color(0xEE3E2723)]),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFFFD700), width: 0.8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/images/pcm_logo.png', width: logoSize, height: logoSize, errorBuilder: (_, __, ___) => Image.asset('assets/images/logo.png', width: logoSize, height: logoSize, errorBuilder: (_, __, ___) => const Icon(Icons.verified_rounded, color: Color(0xFFFFD700), size: 14))),
            const SizedBox(width: 4),
            Text(brandText.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (!showBadge) return child;
    return LayoutBuilder(builder: (_, box) {
      final hasSize = box.hasBoundedWidth && box.hasBoundedHeight;
      final canFullStrip = showQrStrip && hasSize && box.maxWidth >= 145 && box.maxHeight >= 115;
      final canMiniQr = showQrStrip && hasSize && !canFullStrip && box.maxWidth >= 66 && box.maxHeight >= 66;
      return Stack(children: [
        child,
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: PcmUndergroundPainter(compact: !hasSize || box.maxWidth < 200)))),
        Positioned.fill(child: IgnorePointer(child: Align(alignment: logoAlignment, child: _badge()))),
        if (canFullStrip)
          Positioned(
            left: 5, right: 5, bottom: 5,
            child: IgnorePointer(child: PcmPhotoQrContactStrip(compact: box.maxWidth < 280 || box.maxHeight < 170, ultraCompact: box.maxWidth < 200 || box.maxHeight < 135)),
          )
        else if (canMiniQr)
          Positioned(
            left: 4, bottom: 4,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.amber, width: 0.5)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.qr_code_2, size: 10, color: Colors.white),
                  SizedBox(width: 2),
                  Text('PCM', style: TextStyle(color: Colors.amber, fontSize: 6.5, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
          ),
      ]);
    });
  }
}
