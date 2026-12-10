import 'package:flutter/material.dart';
import 'admin_photo_gallery_card.dart';
import 'home_banner_widget.dart';

class PromoAndGalleryRow extends StatelessWidget {
  const PromoAndGalleryRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: HomeBannerWidget()),
          SizedBox(width: 10),
          Expanded(flex: 2, child: AdminPhotoGalleryCard()),
        ],
      ),
    );
  }
}
