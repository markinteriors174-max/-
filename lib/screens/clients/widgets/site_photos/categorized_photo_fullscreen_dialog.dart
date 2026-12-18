import 'dart:convert';
import 'package:flutter/material.dart';
import '../../helpers/site_photos/categorized_photo_item.dart';

class CategorizedPhotoFullscreenDialog extends StatelessWidget {
  final CategorizedPhotoItem item;

  const CategorizedPhotoFullscreenDialog({super.key, required this.item});

  static Future<void> show(BuildContext context, CategorizedPhotoItem item) {
    return showDialog(
      context: context,
      builder: (ctx) => CategorizedPhotoFullscreenDialog(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.source.startsWith('data:image'))
            Image.memory(base64Decode(item.source.split(',').last), fit: BoxFit.contain)
          else
            const Icon(Icons.broken_image, size: 60, color: Colors.white),
          if (item.caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(item.caption, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CLOSE', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}
