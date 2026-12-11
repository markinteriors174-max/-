import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'gallery_catalog_options.dart';
import 'gallery_data_service.dart';
import 'gallery_photo_item.dart';
import 'gallery_rooms_list_view.dart';
import 'gallery_room_photos_screen.dart';
import 'gallery_tile_widget.dart';
import 'gallery_upload_dialog.dart';
import 'photo_gallery_viewer_screen.dart';

class AdminPhotoGalleryScreen extends StatefulWidget {
  const AdminPhotoGalleryScreen({super.key});

  @override
  State<AdminPhotoGalleryScreen> createState() => _AdminPhotoGalleryScreenState();
}

class _AdminPhotoGalleryScreenState extends State<AdminPhotoGalleryScreen> {
  late final Stream<List<GalleryPhotoItem>> _photoStream;
  String _selectedTab = 'All';

  @override
  void initState() {
    super.initState();
    _photoStream = GalleryDataService.watchAllPhotos();
  }

  Future<void> _openUpload() => showDialog<bool>(context: context, builder: (_) => const GalleryUploadDialog());

  Widget _buildGrid(List<GalleryPhotoItem> items, List<GalleryPhotoItem> all) {
    if (items.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.photo_library_outlined, size: 48, color: Colors.black38),
        const SizedBox(height: 10),
        Text(_selectedTab == 'All' ? 'No uploaded photos yet.\nTap Upload Photo to add site or room photos.' : 'No uploaded photos in $_selectedTab yet.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
      ])));
    }
    return LayoutBuilder(builder: (_, box) {
      final cols = box.maxWidth >= 900 ? 4 : (box.maxWidth >= 560 ? 3 : 2);
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.9),
        itemCount: items.length,
        itemBuilder: (_, idx) {
          final item = items[idx];
          final rName = item.roomName.trim();
          final roomList = _selectedTab == 'All' && rName.isNotEmpty ? GalleryDataService.photosForRoom(all, rName) : items;
          return GalleryTileWidget(
            item: item,
            roomPhotoCount: _selectedTab == 'All' ? roomList.length : 1,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => (_selectedTab == 'All' && roomList.length > 1) ? GalleryRoomPhotosScreen(roomName: rName) : PhotoGalleryViewerScreen(photos: roomList, initialIndex: _selectedTab == 'All' ? 0 : idx))),
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('PHOTO GALLERY', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)), backgroundColor: AppColors.border, foregroundColor: Colors.white, actions: [IconButton(icon: const Icon(Icons.add_a_photo_outlined), tooltip: 'Upload Photo', onPressed: _openUpload)]),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: AppColors.border, foregroundColor: Colors.white, onPressed: _openUpload, icon: const Icon(Icons.upload_rounded), label: const Text('Upload Photo')),
      body: StreamBuilder<List<GalleryPhotoItem>>(
        stream: _photoStream,
        initialData: const <GalleryPhotoItem>[],
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <GalleryPhotoItem>[];
          final uploadedRooms = all.map((p) => p.roomName.trim()).where((r) => r.isNotEmpty).toSet().toList();
          final tabs = ['All', 'Rooms', ...uploadedRooms];
          if (!tabs.contains(_selectedTab)) _selectedTab = 'All';
          final filtered = _selectedTab == 'All' ? GalleryDataService.latestPerRoom(all) : GalleryDataService.photosForRoom(all, _selectedTab);
          return Column(children: [
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final tab = tabs[i];
                  final label = tab == 'All' ? 'All (${all.length})' : (tab == 'Rooms' ? 'Rooms (${GalleryCatalogOptions.roomNames.length})' : tab);
                  final selected = tab == _selectedTab;
                  return ChoiceChip(label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: selected ? Colors.white : AppColors.border)), selected: selected, selectedColor: AppColors.border, backgroundColor: Colors.white, onSelected: (_) => setState(() => _selectedTab = tab));
                },
              ),
            ),
            Expanded(child: _selectedTab == 'Rooms' ? GalleryRoomsListView(allPhotos: all) : _buildGrid(filtered, all)),
          ]);
        },
      ),
    );
  }
}
