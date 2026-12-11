import 'package:flutter/material.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../../home/gallery/gallery_watermark_overlay.dart';
import '../helpers/client_site_photo_entry.dart';

class ClientSitePhotoFullscreen {
  static Future<void> show(BuildContext context, ClientSitePhotoEntry entry) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(fit: StackFit.expand, children: [
          InteractiveViewer(minScale: 0.8, maxScale: 4.0, child: GalleryImageWidget(source: entry.source, fit: BoxFit.contain)),
          const GalleryWatermarkOverlay(compact: false),
          Positioned(
            top: 16, left: 16, right: 16,
            child: SafeArea(
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                    child: Text(entry.clientName.isEmpty ? entry.roomName : '${entry.clientName} • ${entry.roomName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  ),
                ),
                IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: Colors.white, size: 28), style: IconButton.styleFrom(backgroundColor: Colors.black54)),
              ]),
            ),
          ),
          Positioned(
            left: 14, right: 14, bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(entry.roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                      if (entry.designs.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Wrap(spacing: 5, runSpacing: 4, children: entry.designs.map((d) => Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: Colors.amber.shade700.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.amber.shade300, width: 0.7)), child: Text(d.detail.isNotEmpty ? '${d.displayTag} (${d.detail})' : d.displayTag, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800)))).toList()),
                      ],
                      if (entry.dimensionsText.isNotEmpty || entry.rateText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text([entry.rateText, entry.dimensionsText].where((s) => s.isNotEmpty).join(' • '), style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600)),
                      ],
                    ]),
                  ),
                  if (entry.priceText.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(flex: 0, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(8)), child: Text(entry.priceText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)))),
                  ],
                ]),
                const SizedBox(height: 6),
                const PcmPhotoQrContactStrip(compact: false),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
