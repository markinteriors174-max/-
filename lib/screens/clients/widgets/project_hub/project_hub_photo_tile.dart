import 'package:flutter/material.dart';
import '../../../home/gallery/gallery_image_widget.dart';
import '../../../home/gallery/gallery_watermark_overlay.dart';

class ProjectHubPhotoTile extends StatelessWidget {
  final String url;
  final VoidCallback onTap;

  const ProjectHubPhotoTile({super.key, required this.url, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final lower = url.toLowerCase();
    final tag = lower.contains('/profile_') ? 'SELFIE' : (lower.contains('/gallery_') ? 'REF' : 'SITE');
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          color: Colors.white,
          child: Stack(fit: StackFit.expand, children: [
            GalleryImageWidget(source: url, cacheWidth: 360),
            const GalleryWatermarkOverlay(compact: true, showQrContact: true),
            Positioned(
              top: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  static void showFullscreen(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Stack(alignment: Alignment.center, children: [
          InteractiveViewer(
            panEnabled: true, minScale: 0.5, maxScale: 4.0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(fit: StackFit.expand, children: [
                  GalleryImageWidget(source: url, fit: BoxFit.contain, iconSize: 56),
                  const GalleryWatermarkOverlay(compact: false, showQrContact: true),
                ]),
              ),
            ),
          ),
          Positioned(
            top: 10, right: 10,
            child: CircleAvatar(backgroundColor: Colors.black54, child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context))),
          ),
        ]),
      ),
    );
  }
}
