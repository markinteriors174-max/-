import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../../home/gallery/gallery_watermark_overlay.dart';
import '../helpers/client_site_photo_entry.dart';
import 'client_site_photo_share_helper.dart';

class ClientSitePhotoCard extends StatelessWidget {
  final ClientSitePhotoEntry entry;
  final String? versionBadge;
  final VoidCallback onTapPreview;
  final VoidCallback? onEditEntry;
  final VoidCallback? onDeleteAttached;

  const ClientSitePhotoCard({super.key, required this.entry, this.versionBadge, required this.onTapPreview, this.onEditEntry, this.onDeleteAttached});

  Widget _chip(String label, Color bg, Color border) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5), border: Border.all(color: border, width: 0.7)),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border.withValues(alpha: 0.2)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: GestureDetector(
            onTap: onTapPreview,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
              child: Stack(fit: StackFit.expand, children: [
                GalleryImageWidget(source: entry.source, fit: BoxFit.cover, cacheWidth: 640),
                const GalleryWatermarkOverlay(compact: true),
                if ((versionBadge ?? '').isNotEmpty)
                  Positioned(top: 6, left: 6, child: _chip(versionBadge!, AppColors.border.withValues(alpha: 0.9), Colors.amber.shade200)),
                Positioned(
                  left: 6, right: 6, bottom: 6,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                    if (entry.designs.isNotEmpty) Wrap(spacing: 4, runSpacing: 3, children: entry.designs.map((d) => _chip(d.displayTag, Colors.black.withValues(alpha: 0.72), Colors.amber.shade300)).toList()),
                    if (entry.rateText.isNotEmpty || entry.priceText.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Wrap(spacing: 4, runSpacing: 3, children: [
                        if (entry.rateText.isNotEmpty) _chip(entry.rateText, const Color(0xFF0369A1).withValues(alpha: 0.92), Colors.lightBlueAccent),
                        if (entry.priceText.isNotEmpty) _chip(entry.priceText, const Color(0xFF15803D).withValues(alpha: 0.94), Colors.greenAccent),
                      ]),
                    ],
                    const SizedBox(height: 4),
                    const PcmPhotoQrContactStrip(compact: true, ultraCompact: true),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
              child: GestureDetector(
                onTap: onTapPreview,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(entry.roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.border)),
                  if (entry.dimensionsText.isNotEmpty) Text(entry.dimensionsText, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black54)),
                  if (entry.boardName.isNotEmpty) Text('Board: ${entry.boardName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.premiumGold)),
                ]),
              ),
            ),
            if (onEditEntry != null) IconButton(icon: const Icon(Icons.edit_outlined, size: 17, color: AppColors.border), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 26, minHeight: 26), tooltip: 'Load in Calculator', onPressed: onEditEntry),
            IconButton(icon: const Icon(Icons.share, size: 17, color: Color(0xFF1976D2)), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 26, minHeight: 26), tooltip: 'Share Photo', onPressed: () => ClientSitePhotoShareHelper.share(context, entry)),
            if (onDeleteAttached != null) IconButton(icon: const Icon(Icons.delete_outline, size: 17, color: AppColors.alertRed), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 26, minHeight: 26), tooltip: 'Delete', onPressed: onDeleteAttached),
          ]),
        ),
      ]),
    );
  }
}
