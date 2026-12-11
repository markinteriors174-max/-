import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../../home/gallery/gallery_photo_item.dart';
import '../../home/gallery/gallery_watermark_overlay.dart';
import '../../home/gallery/photo_gallery_viewer_screen.dart';
import '../../home/gallery/public_gallery_sync_helper.dart';
import '../../home/widgets/home_banner_widget.dart';

class WebsiteGallery extends StatelessWidget {
  const WebsiteGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const HomeBannerWidget(),
        const SizedBox(height: 18),
        Text('Photo Gallery', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: AppColors.border)),
        const SizedBox(height: 4),
        const Text('All live finished ceiling & site works • Premium Ceiling Masters', style: TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 14),
        StreamBuilder<List<GalleryPhotoItem>>(
          stream: PublicGallerySyncHelper.watchPublicGallery(),
          initialData: PublicGallerySyncHelper.latestCached,
          builder: (ctx, snap) {
            final photos = snap.data ?? const <GalleryPhotoItem>[];
            if (photos.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                child: const Text('Gallery photos uploaded by Admin will appear here live.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12.5)),
              );
            }
            return LayoutBuilder(builder: (_, box) {
              final cols = box.maxWidth >= 900 ? 4 : (box.maxWidth >= 560 ? 3 : 2);
              return GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: box.maxWidth < 500 ? 0.8 : 0.92),
                itemCount: photos.length,
                itemBuilder: (_, i) {
                  final it = photos[i];
                  final label = it.roomName.isNotEmpty ? it.roomName : it.title;
                  return InkWell(
                    onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => PhotoGalleryViewerScreen(photos: photos, initialIndex: i))),
                    borderRadius: BorderRadius.circular(12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(fit: StackFit.expand, children: [
                        GalleryImageWidget(source: it.source, isAsset: false, cacheWidth: 420),
                        const GalleryWatermarkOverlay(compact: true),
                        Positioned(left: 0, right: 0, bottom: 0, child: Container(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 5),
                          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withValues(alpha: 0.9), Colors.black.withValues(alpha: 0.5), Colors.transparent])),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                            if (it.hasMeters || it.boardName.isNotEmpty) Text([if (it.hasMeters) '${it.widthM!.toStringAsFixed(1)}×${it.lengthM!.toStringAsFixed(1)}${it.unitLabel}', if (it.boardName.isNotEmpty) it.boardName].join(' • '), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3), const PcmPhotoQrContactStrip(compact: true, ultraCompact: true),
                          ]),
                        )),
                      ]),
                    ),
                  );
                },
              );
            });
          },
        ),
      ]),
    );
  }
}
