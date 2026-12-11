import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'package:pcm_wayanad/services/banner_ad_service.dart';
import '../../../theme/app_theme.dart';
import '../gallery/gallery_image_compressor.dart';
import '../gallery/gallery_image_widget.dart';

class PhotoAdManagerDialog {
  static Future<void> show(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    Uint8List? pickedBytes;
    String? errorText;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add / Manage Photo Ads', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border)),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 380,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Name (പേര്) *', errorText: errorText, isDense: true, border: const OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone Number (നമ്പർ)', isDense: true, border: OutlineInputBorder())),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                    if (f == null) return;
                    final b = await f.readAsBytes();
                    setS(() => pickedBytes = b);
                  },
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: Text(pickedBytes == null ? 'Upload Photo' : 'Photo Selected ✓ (${(pickedBytes!.length / 1024).toStringAsFixed(0)} KB)'),
                ),
                const SizedBox(height: 10),
                StreamBuilder<List<BannerAdItem>>(
                  stream: BannerAdService.instance.streamBanners(),
                  builder: (_, snap) {
                    final list = (snap.data ?? const <BannerAdItem>[]).where((b) => b.id != 'default_pcm_promo').toList();
                    if (list.isEmpty) return const Text('No uploaded photo ads yet.', style: TextStyle(fontSize: 11, color: Colors.black54));
                    return Column(
                      children: list.map((ad) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: SizedBox(width: 40, height: 40, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: GalleryImageWidget(source: ad.mediaUrl, fit: BoxFit.cover, iconSize: 18))),
                        title: Text(ad.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        subtitle: Text(ad.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18), onPressed: () => BannerAdService.instance.deleteBanner(ad.id)),
                      )).toList(),
                    );
                  },
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
              onPressed: saving ? null : () async {
                if (nameCtrl.text.trim().isEmpty) { setS(() => errorText = 'Name (പേര്) നിർബന്ധമാണ്'); return; }
                if (pickedBytes == null) { setS(() => errorText = 'Please upload a photo'); return; }
                setS(() { saving = true; errorText = null; });
                final dataUri = await GalleryImageCompressor.compressToDataUri(pickedBytes!);
                final item = BannerAdItem(
                  id: 'ad_${DateTime.now().millisecondsSinceEpoch}',
                  title: nameCtrl.text.trim(),
                  subtitle: phoneCtrl.text.trim(),
                  mediaUrl: dataUri,
                  mediaType: 'image',
                  discountPercent: 0,
                  isActive: true,
                );
                await BannerAdService.instance.addBanner(item);
                nameCtrl.clear(); phoneCtrl.clear();
                setS(() { pickedBytes = null; saving = false; });
              },
              child: Text(saving ? 'Saving...' : 'Save Ad'),
            ),
          ],
        ),
      ),
    );
  }
}
