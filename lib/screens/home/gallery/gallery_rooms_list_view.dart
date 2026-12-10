import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../calculator/helpers/room_selector_helper.dart';
import 'gallery_catalog_options.dart';
import 'gallery_data_service.dart';
import 'gallery_photo_item.dart';
import 'gallery_room_photos_screen.dart';

class GalleryRoomsListView extends StatefulWidget {
  final List<GalleryPhotoItem> allPhotos;
  const GalleryRoomsListView({super.key, required this.allPhotos});

  @override
  State<GalleryRoomsListView> createState() => _GalleryRoomsListViewState();
}

class _GalleryRoomsListViewState extends State<GalleryRoomsListView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final rooms = GalleryCatalogOptions.roomNames.where((r) => r.toLowerCase().contains(q)).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search ${GalleryCatalogOptions.roomNames.length} room names...',
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            itemCount: rooms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, i) {
              final room = rooms[i];
              final roomPhotos = GalleryDataService.photosForRoom(widget.allPhotos, room);
              final cat = GalleryCatalogOptions.categoryForRoom(room);
              final first = roomPhotos.isNotEmpty ? roomPhotos.first : null;
              final meta = first != null && (first.hasMeters || first.boardName.isNotEmpty)
                  ? [if (first.hasMeters) '${first.widthM!.toStringAsFixed(1)}×${first.lengthM!.toStringAsFixed(1)}m', if (first.boardName.isNotEmpty) first.boardName].join(' • ')
                  : cat;
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: roomPhotos.isNotEmpty ? Colors.amber.shade400 : Colors.grey.shade200)),
                  leading: CircleAvatar(backgroundColor: AppColors.border.withValues(alpha: 0.1), child: Icon(RoomSelectorHelper.getCategoryIcon(cat), color: AppColors.border, size: 20)),
                  title: Text(room, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: roomPhotos.isNotEmpty ? Colors.amber.shade100 : Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                        child: Text('${roomPhotos.length}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: roomPhotos.isNotEmpty ? Colors.brown.shade900 : Colors.black45)),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 18, color: Colors.black45),
                    ],
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GalleryRoomPhotosScreen(roomName: room))),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
