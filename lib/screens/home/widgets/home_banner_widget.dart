import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'package:pcm_wayanad/services/banner_ad_service.dart';
import 'offer_banner_slider.dart';
import 'photo_ad_manager_dialog.dart';

class HomeBannerWidget extends StatefulWidget {
  const HomeBannerWidget({super.key});
  @override
  State<HomeBannerWidget> createState() => _HomeBannerWidgetState();
}

class _HomeBannerWidgetState extends State<HomeBannerWidget> {
  late final Stream<List<BannerAdItem>> _bannerStream;
  @override
  void initState() { super.initState(); _bannerStream = BannerAdService.instance.streamBanners(); }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BannerAdItem>>(
      stream: _bannerStream,
      initialData: const [BannerAdService.defaultBanner],
      builder: (context, snapshot) {
        final banners = snapshot.data ?? const <BannerAdItem>[];
        return OfferBannerSlider(
          banners: banners.isEmpty ? const [BannerAdService.defaultBanner] : banners,
          onTap: () => PhotoAdManagerDialog.show(context),
        );
      },
    );
  }
}
