import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'package:pcm_wayanad/services/banner_media_picker_helper.dart';

class AddBannerDialog extends StatefulWidget {
  final void Function(BannerAdItem item, Uint8List? bytes, String? fileName) onSave;
  const AddBannerDialog({super.key, required this.onSave});

  @override
  State<AddBannerDialog> createState() => _AddBannerDialogState();
}

class _AddBannerDialogState extends State<AddBannerDialog> {
  String _mediaType = 'image';
  PickedBannerMedia? _pickedMedia;
  final _pctCtrl = TextEditingController(text: '10');
  final _titleCtrl = TextEditingController();
  final _subCtrl = TextEditingController();

  Future<void> _pickFile() async {
    final isVideo = _mediaType == 'video';
    final media = await pickBannerMedia(isVideo: isVideo);
    if (media != null) {
      setState(() => _pickedMedia = media);
    }
  }

  void _submit() {
    final pct = double.tryParse(_pctCtrl.text.trim()) ?? 0;
    if (_titleCtrl.text.trim().isEmpty) return;
    final url = _pickedMedia?.name ?? 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?q=80&w=800&auto=format&fit=crop';

    final item = BannerAdItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mediaType: _mediaType,
      mediaUrl: url,
      discountPercent: pct,
      title: _titleCtrl.text.trim(),
      subtitle: _subCtrl.text.trim(),
    );
    widget.onSave(item, _pickedMedia?.bytes, _pickedMedia?.name);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Add Offer Banner', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _mediaType,
              style: const TextStyle(color: Colors.black87),
              items: const [
                DropdownMenuItem(value: 'image', child: Text('Photo Banner')),
                DropdownMenuItem(value: 'video', child: Text('Video Banner')),
              ],
              onChanged: (v) => setState(() {
                _mediaType = v ?? 'image';
                _pickedMedia = null;
              }),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.photo_library),
              label: Text(_pickedMedia == null ? 'Pick ${_mediaType == 'video' ? 'Video' : 'Photo'} from Gallery' : 'Selected: ${_pickedMedia!.name}'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pctCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.black87),
              decoration: const InputDecoration(labelText: 'Offer Percentage (%)'),
            ),
            TextField(
              controller: _titleCtrl,
              style: const TextStyle(color: Colors.black87),
              decoration: const InputDecoration(labelText: 'Banner Title'),
            ),
            TextField(
              controller: _subCtrl,
              style: const TextStyle(color: Colors.black87),
              decoration: const InputDecoration(labelText: 'Subtitle / Offer Note'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.black54))),
        ElevatedButton(onPressed: _submit, style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white), child: const Text('Add Banner')),
      ],
    );
  }
}
