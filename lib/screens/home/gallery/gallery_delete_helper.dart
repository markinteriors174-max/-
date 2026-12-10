import 'package:flutter/material.dart';
import 'gallery_photo_item.dart';
import 'gallery_storage_helper.dart';

class GalleryDeleteHelper {
  static Future<bool> confirmAndDelete(BuildContext context, GalleryPhotoItem item) async {
    final label = item.roomName.isNotEmpty ? item.roomName : item.title;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Photo?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        content: Text('Remove "$label" from Photo Gallery?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    await GalleryStorageHelper.deletePhoto(item);
    return true;
  }
}
