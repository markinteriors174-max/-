import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'gallery_data_service.dart';
import 'gallery_photo_item.dart';
import 'gallery_tile_widget.dart';
import 'gallery_upload_dialog.dart';
import 'photo_gallery_viewer_screen.dart';

class GalleryRoomPhotosScreen extends StatefulWidget {
  final String roomName;
  const GalleryRoomPhotosScreen({super.key, required this.roomName});

  @override
  State<GalleryRoomPhotosScreen> createState() => _GalleryRoomPhotosScreenState();
}

class _GalleryRoomPhotosScreenState extends State<GalleryRoomPhotosScreen> {
  late final Stream<List<GalleryPhotoItem>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = GalleryDataService.watchAllPhotos();
  }

  Future<void> _uploadForRoom() async {
    await showDialog<bool>(context: context, builder: (_) => GalleryUploadDialog(initialRoomName: widget.roomName));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        actions: [IconButton(icon: const Icon(Icons.add_a_photo_outlined), tooltip: 'Add Photo', onPressed: _uploadForRoom)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
        onPressed: _uploadForRoom,
        icon: const Icon(Icons.upload_rounded),
        label: const Text('Add Photo'),
      ),
      body: StreamBuilder<List<GalleryPhotoItem>>(
        stream: _stream,
        initialData: const <GalleryPhotoItem>[],
        builder: (context, snapshot) {
          final roomPhotos = GalleryDataService.photosForRoom(snapshot.data ?? const [], widget.roomName);
          if (roomPhotos.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.photo_library_outlined, size: 48, color: Colors.black38),
                    const SizedBox(height: 10),
                    Text('No photos uploaded for ${widget.roomName} yet.', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: _uploadForRoom, icon: const Icon(Icons.upload), label: const Text('Upload Photo')),
                  ],
                ),
              ),
            );
          }
          return LayoutBuilder(builder: (_, box) {
            final cols = box.maxWidth >= 900 ? 4 : (box.maxWidth >= 560 ? 3 : 2);
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.9),
              itemCount: roomPhotos.length,
              itemBuilder: (_, idx) => GalleryTileWidget(
                item: roomPhotos[idx],
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoGalleryViewerScreen(photos: roomPhotos, initialIndex: idx))),
              ),
            );
          });
        },
      ),
    );
  }
}
