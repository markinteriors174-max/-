import 'package:flutter/material.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import 'gallery_delete_helper.dart';
import 'gallery_image_widget.dart';
import 'gallery_photo_item.dart';
import 'gallery_share_action.dart';
import 'gallery_storage_helper.dart';
import 'gallery_watermark_overlay.dart';

class GalleryTileWidget extends StatelessWidget {
  final GalleryPhotoItem item;
  final VoidCallback onTap;
  final int roomPhotoCount;

  const GalleryTileWidget({super.key, required this.item, required this.onTap, this.roomPhotoCount = 1});

  Widget _actionPill(IconData icon, String tooltip, VoidCallback onPressed) => Material(
        color: Colors.black54,
        shape: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Padding(padding: const EdgeInsets.all(5), child: Icon(icon, color: Colors.white, size: 14)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final label = item.roomName.isNotEmpty ? item.roomName : item.title;
    final subParts = <String>[
      if (item.hasMeters) '${item.widthM!.toStringAsFixed(1)}×${item.lengthM!.toStringAsFixed(1)}${item.unitLabel}',
      if (item.rate > 0) '@₹${item.rate.toStringAsFixed(0)}',
      if (item.amount > 0) '₹${item.amount.toStringAsFixed(0)}',
      if (item.boardName.isNotEmpty) item.boardName,
      if (roomPhotoCount > 1) '$roomPhotoCount edits',
    ];
    final canDelete = !GalleryStorageHelper.isBuiltInAsset(item);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.amber.shade200, width: 1.2)),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          GalleryImageWidget(source: item.source, isAsset: item.isAsset, cacheWidth: 360),
          const GalleryWatermarkOverlay(compact: true),
          Positioned(
            top: 6, left: 6,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _actionPill(Icons.share_outlined, 'Share', () => GalleryShareAction.run(context, item)),
              if (canDelete) ...[
                const SizedBox(width: 4),
                _actionPill(Icons.delete_outline, 'Delete', () => GalleryDeleteHelper.confirmAndDelete(context, item)),
              ],
            ]),
          ),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withValues(alpha: 0.9), Colors.black.withValues(alpha: 0.55), Colors.transparent])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                if (subParts.isNotEmpty)
                  Text(subParts.join(' • '), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                const PcmPhotoQrContactStrip(compact: true, ultraCompact: true),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
