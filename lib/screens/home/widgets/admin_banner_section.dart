import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'add_banner_dialog.dart';

class AdminBannerSection extends StatelessWidget {
  final List<BannerAdItem> banners;
  final void Function(BannerAdItem item, Uint8List? bytes, String? fileName) onAddBanner;
  final ValueChanged<String> onDeleteBanner;

  const AdminBannerSection({
    super.key,
    required this.banners,
    required this.onAddBanner,
    required this.onDeleteBanner,
  });

  void _openAddDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AddBannerDialog(onSave: onAddBanner),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Banner Ads & Offers',
                  style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openAddDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Banner'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (banners.isEmpty)
              const Text('No banners added yet.', style: TextStyle(color: Colors.black54))
            else
              ...banners.map(
                (b) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(b.mediaType == 'video' ? Icons.videocam : Icons.image),
                  title: Text('${b.title} (${b.discountPercent.toStringAsFixed(0)}%)',
                      style: const TextStyle(color: Colors.black87)),
                  subtitle: Text(b.mediaUrl,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => onDeleteBanner(b.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
