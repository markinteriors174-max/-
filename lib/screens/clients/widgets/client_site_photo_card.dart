import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_exporter.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../../home/gallery/gallery_watermark_overlay.dart';
import '../helpers/client_site_photo_entry.dart';

class ClientSitePhotoCard extends StatelessWidget {
  final ClientSitePhotoEntry entry;
  final VoidCallback onTapPreview;
  final VoidCallback? onEditEntry;
  final VoidCallback? onDeleteAttached;

  const ClientSitePhotoCard({super.key, required this.entry, required this.onTapPreview, this.onEditEntry, this.onDeleteAttached});

  Future<void> _sharePhoto(BuildContext context) async {
    final png = await GalleryImageExporter.renderAnnotatedPng(source: entry.source, roomName: entry.roomName, width: entry.width, length: entry.length, unitLabel: entry.unitLabel, amount: entry.amount, clientName: entry.clientName, boardName: entry.boardName, designs: entry.designs);
    if (png.isEmpty || !context.mounted) return;
    final safeRoom = entry.roomName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    try {
      await Share.shareXFiles([XFile.fromData(png, mimeType: 'image/png', name: 'PCM_$safeRoom.png')], text: '${entry.roomName} ${entry.dimensionsText} ${entry.priceText}'.trim());
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Prepared ${entry.roomName} image for export')));
    }
  }

  Widget _designChip(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(5), border: Border.all(color: Colors.amber.shade300, width: 0.7)),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    final showOverlay = entry.designs.isNotEmpty || entry.priceText.isNotEmpty;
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
                if (showOverlay)
                  Positioned(
                    left: 6,
                    right: 6,
                    bottom: 6,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      if (entry.designs.isNotEmpty) Wrap(spacing: 4, runSpacing: 4, children: entry.designs.map((d) => _designChip(d.label)).toList()),
                      if (entry.priceText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF15803D).withValues(alpha: 0.94), borderRadius: BorderRadius.circular(6)), child: Text(entry.priceText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11))),
                      ],
                    ]),
                  ),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(entry.roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.border)),
              if (entry.dimensionsText.isNotEmpty) Text(entry.dimensionsText, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black54)),
              if (entry.boardName.isNotEmpty) Text('Board: ${entry.boardName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.premiumGold)),
            ])),
            if (onEditEntry != null) IconButton(icon: const Icon(Icons.edit_outlined, size: 17, color: AppColors.border), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 26, minHeight: 26), tooltip: 'Edit Item', onPressed: onEditEntry),
            IconButton(icon: const Icon(Icons.share, size: 17, color: Color(0xFF1976D2)), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 26, minHeight: 26), tooltip: 'Share Photo', onPressed: () => _sharePhoto(context)),
            if (onDeleteAttached != null) IconButton(icon: const Icon(Icons.delete_outline, size: 17, color: AppColors.alertRed), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 26, minHeight: 26), tooltip: 'Remove', onPressed: onDeleteAttached),
          ]),
        ),
      ]),
    );
  }
}
