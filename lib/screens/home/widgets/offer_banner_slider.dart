import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import '../gallery/gallery_image_widget.dart';

class OfferBannerSlider extends StatelessWidget {
  final List<BannerAdItem> banners;
  const OfferBannerSlider({super.key, required this.banners});

  @override
  Widget build(BuildContext context) {
    final active = banners.where((b) => b.isActive).toList();
    if (active.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 155,
      child: LayoutBuilder(
        builder: (context, box) {
          final cardWidth = active.length == 1
              ? box.maxWidth
              : math.min(280.0, math.max(150.0, box.maxWidth * 0.88));
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: active.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _BannerCard(item: active[i], width: cardWidth),
          );
        },
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final BannerAdItem item;
  final double width;
  const _BannerCard({required this.item, required this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 155,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.mediaUrl.isNotEmpty && item.mediaType != 'video')
              GalleryImageWidget(source: item.mediaUrl, isAsset: item.mediaUrl.startsWith('assets/'))
            else
              Container(color: const Color(0xFF1E56A0)),
            Container(color: Colors.black.withValues(alpha: 0.48)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(4)),
                          child: Text(item.mediaType.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      if (item.discountPercent > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(20)),
                          child: Text('${item.discountPercent.toStringAsFixed(0)}% OFF', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10.5)),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(item.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
