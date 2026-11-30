import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';

class OfferBannerSlider extends StatelessWidget {
  final List<BannerAdItem> banners;
  const OfferBannerSlider({super.key, required this.banners});

  @override
  Widget build(BuildContext context) {
    final active = banners.where((b) => b.isActive).toList();
    if (active.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 155,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: active.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _BannerCard(item: active[i]),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final BannerAdItem item;
  const _BannerCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final bool hasImage = item.mediaUrl.startsWith('http') || item.mediaUrl.startsWith('data:image');

    return Container(
      width: 320,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E56A0),
        borderRadius: BorderRadius.circular(14),
        image: hasImage
            ? DecorationImage(
                image: item.mediaUrl.startsWith('data:image')
                    ? MemoryImage(base64Decode(item.mediaUrl.split(',').last)) as ImageProvider
                    : NetworkImage(item.mediaUrl),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.45), BlendMode.darken),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(4)),
                child: Text(item.mediaType.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              if (item.discountPercent > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${item.discountPercent.toStringAsFixed(0)}% OFF',
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
