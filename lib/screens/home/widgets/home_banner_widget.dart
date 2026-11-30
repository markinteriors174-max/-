import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'package:pcm_wayanad/services/banner_ad_service.dart';
import 'offer_banner_slider.dart';

class HomeBannerWidget extends StatelessWidget {
  const HomeBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BannerAdItem>>(
      stream: BannerAdService.instance.streamBanners(),
      builder: (context, snapshot) {
        final banners = snapshot.data ?? [];
        if (banners.isEmpty) {
          return FutureBuilder<List<BannerAdItem>>(
            future: BannerAdService.instance.loadBanners(),
            builder: (context, snap) {
              final loaded = snap.data ?? [];
              return OfferBannerSlider(banners: loaded);
            },
          );
        }
        return OfferBannerSlider(banners: banners);
      },
    );
  }
}
