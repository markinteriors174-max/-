import 'package:flutter/material.dart';
import '../../../../models/client_model.dart';
import '../../../../theme/app_theme.dart';
import '../../helpers/site_photos/categorized_photo_item.dart';
import '../../helpers/site_photos/categorized_photos_storage_helper.dart';
import 'categorized_photo_add_dialog.dart';
import 'categorized_photo_fullscreen_dialog.dart';
import 'categorized_photo_tile.dart';

class CategorizedPhotosGalleryDialog extends StatefulWidget {
  final Client client;

  const CategorizedPhotosGalleryDialog({super.key, required this.client});

  static Future<void> show(BuildContext context, {required Client client}) {
    return showDialog(context: context, builder: (ctx) => CategorizedPhotosGalleryDialog(client: client));
  }

  @override
  State<CategorizedPhotosGalleryDialog> createState() => _CategorizedPhotosGalleryDialogState();
}

class _CategorizedPhotosGalleryDialogState extends State<CategorizedPhotosGalleryDialog> {
  List<CategorizedPhotoItem> _photos = [];
  String _selectedCategory = 'Before';
  bool _loading = true;
  final List<String> _categories = ['Before', 'Framing', 'Finishing'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await CategorizedPhotosStorageHelper.loadPhotos(widget.client.unitNumber);
    if (mounted) setState(() { _photos = list; _loading = false; });
  }

  Future<void> _save(List<CategorizedPhotoItem> updated) async {
    setState(() => _photos = updated);
    await CategorizedPhotosStorageHelper.savePhotos(widget.client.unitNumber, updated);
  }

  void _addPhoto() {
    CategorizedPhotoAddDialog.show(context, onAdd: (newItem) {
      final list = List<CategorizedPhotoItem>.from(_photos)..add(newItem);
      _save(list);
    });
  }

  void _deletePhoto(CategorizedPhotoItem item) {
    final list = _photos.where((e) => e.id != item.id).toList();
    _save(list);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _photos.where((e) => e.category == _selectedCategory).toList();

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text('${widget.client.clientName} • Site Gallery (${_photos.length})', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border), overflow: TextOverflow.ellipsis)),
          IconButton(icon: const Icon(Icons.add_a_photo, color: AppColors.alertRed), onPressed: _addPhoto, tooltip: 'Add Site Photo'),
        ],
      ),
      content: SizedBox(
        width: 460, height: 400,
        child: Column(
          children: [
            Row(children: _categories.map((cat) {
              final isSel = cat == _selectedCategory, count = _photos.where((e) => e.category == cat).length;
              return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: ChoiceChip(label: Text('$cat ($count)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.border)), selected: isSel, selectedColor: AppColors.border, onSelected: (_) => setState(() => _selectedCategory = cat))));
            }).toList()),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.border))
                  : filtered.isEmpty
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.photo_library_outlined, size: 48, color: Colors.black38), const SizedBox(height: 8), Text('No $_selectedCategory photos yet.', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))]))
                      : GridView.builder(gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.1), itemCount: filtered.length, itemBuilder: (ctx, idx) => CategorizedPhotoTile(item: filtered[idx], onTap: () => CategorizedPhotoFullscreenDialog.show(context, filtered[idx]), onDelete: () => _deletePhoto(filtered[idx]))),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.bold)))],
    );
  }
}
