import 'package:flutter/material.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import '../gallery/admin_photo_gallery_screen.dart';
import '../gallery/gallery_image_widget.dart';
import '../gallery/gallery_watermark_overlay.dart';

class AdminPhotoGalleryCard extends StatelessWidget {
  const AdminPhotoGalleryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 155,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPhotoGalleryScreen())),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const GalleryImageWidget(source: 'assets/images/hero.jpg', isAsset: true),
                const GalleryWatermarkOverlay(compact: true),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black.withValues(alpha: 0.3), Colors.black.withValues(alpha: 0.84)],
                    ),
                    border: Border.all(color: Colors.amber.shade400, width: 1.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(color: Colors.amber.shade400, borderRadius: BorderRadius.circular(7)),
                          child: const Icon(Icons.photo_library_rounded, color: Colors.black87, size: 15),
                        ),
                      ]),
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Row(children: [
                          Flexible(child: Text('PHOTO GALLERY', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.5))),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios_rounded, color: Colors.amber, size: 11),
                        ]),
                        Text('All Project & Site Photos', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white70, fontSize: 9.5, fontWeight: FontWeight.w600)),
                        SizedBox(height: 3),
                        PcmPhotoQrContactStrip(compact: true, ultraCompact: true),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
