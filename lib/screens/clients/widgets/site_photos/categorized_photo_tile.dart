import 'dart:convert';
import 'package:flutter/material.dart';
import '../../helpers/site_photos/categorized_photo_item.dart';

class CategorizedPhotoTile extends StatelessWidget {
  final CategorizedPhotoItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const CategorizedPhotoTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.source.startsWith('data:image')
                  ? Image.memory(base64Decode(item.source.split(',').last), fit: BoxFit.cover)
                  : Container(color: Colors.grey.shade200, child: const Icon(Icons.photo)),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.black54,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.delete, size: 14, color: Colors.white),
                onPressed: onDelete,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
