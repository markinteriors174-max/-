import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../helpers/client_site_photo_entry.dart';
import 'client_site_photo_fullscreen.dart';

class SiteFolderItemRow extends StatelessWidget {
  final ClientSitePhotoEntry item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SiteFolderItemRow({super.key, required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final designsLabel = item.designs.map((d) => d.label).join(' + ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.black12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        GestureDetector(
          onTap: item.source.isNotEmpty ? () => ClientSitePhotoFullscreen.show(context, item) : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 42,
              height: 42,
              child: item.source.isNotEmpty
                  ? GalleryImageWidget(source: item.source, iconSize: 18, cacheWidth: 120)
                  : Container(color: AppColors.border.withValues(alpha: 0.08), child: const Icon(Icons.straighten, size: 18, color: AppColors.border)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(item.roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: AppColors.border)),
            if (designsLabel.isNotEmpty)
              Text(designsLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF0369A1))),
            if (item.dimensionsText.isNotEmpty)
              Text(item.dimensionsText, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, color: Colors.black54, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          if (item.priceText.isNotEmpty)
            Text(item.priceText.replaceFirst('Total: ', ''), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: Color(0xFF15803D))),
          Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.edit_outlined, size: 15, color: AppColors.border), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 24, minHeight: 24), onPressed: onEdit, tooltip: 'Edit Item'),
            IconButton(icon: const Icon(Icons.delete_outline, size: 15, color: AppColors.alertRed), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 24, minHeight: 24), onPressed: onDelete, tooltip: 'Delete Item'),
          ]),
        ]),
      ]),
    );
  }
}
