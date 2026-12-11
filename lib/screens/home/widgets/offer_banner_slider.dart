import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import '../gallery/gallery_image_widget.dart';
import '../gallery/gallery_watermark_overlay.dart';

class OfferBannerSlider extends StatefulWidget {
  final List<BannerAdItem> banners;
  final VoidCallback? onTap;
  const OfferBannerSlider({super.key, required this.banners, this.onTap});

  @override
  State<OfferBannerSlider> createState() => _OfferBannerSliderState();
}

class _OfferBannerSliderState extends State<OfferBannerSlider> {
  final PageController _pageCtrl = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      final count = widget.banners.where((b) => b.isActive).length;
      if (!mounted || count <= 1 || !_pageCtrl.hasClients) return;
      final next = (_index + 1) % count;
      _pageCtrl.animateToPage(next, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.banners.where((b) => b.isActive).toList();
    if (active.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 155,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageCtrl,
            itemCount: active.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => GestureDetector(
              onTap: widget.onTap,
              child: _BannerCard(item: active[i]),
            ),
          ),
          if (active.length > 1)
            Positioned(
              bottom: 6,
              right: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(active.length, (i) => Container(
                  width: _index == i ? 14 : 6,
                  height: 6,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                    color: _index == i ? Colors.amber : Colors.white54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                )),
              ),
            ),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final BannerAdItem item;
  const _BannerCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.mediaUrl.isNotEmpty && item.mediaType != 'video')
            GalleryImageWidget(source: item.mediaUrl, isAsset: item.mediaUrl.startsWith('assets/'))
          else
            Container(color: const Color(0xFF1E56A0)),
          const GalleryWatermarkOverlay(compact: true),
          Container(color: Colors.black.withValues(alpha: 0.44)),
          Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(4)),
                      child: const Text('AD • TAP TO MANAGE', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
                  Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 10)),
                  const SizedBox(height: 4),
                  const PcmPhotoQrContactStrip(compact: true, ultraCompact: true),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
