import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../theme/app_theme.dart';
import '../../helpers/site_photos/categorized_photo_item.dart';

class CategorizedPhotoAddDialog extends StatefulWidget {
  final ValueChanged<CategorizedPhotoItem> onAdd;

  const CategorizedPhotoAddDialog({super.key, required this.onAdd});

  static Future<void> show(BuildContext context, {required ValueChanged<CategorizedPhotoItem> onAdd}) {
    return showDialog(
      context: context,
      builder: (ctx) => CategorizedPhotoAddDialog(onAdd: onAdd),
    );
  }

  @override
  State<CategorizedPhotoAddDialog> createState() => _CategorizedPhotoAddDialogState();
}

class _CategorizedPhotoAddDialogState extends State<CategorizedPhotoAddDialog> {
  final _captionCtrl = TextEditingController();
  String _selectedCategory = 'Before';
  String? _photoBase64;
  bool _loading = false;

  final List<String> _categories = ['Before', 'Framing', 'Finishing'];

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _loading = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 70, maxWidth: 1024);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _photoBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submit() {
    if (_photoBase64 == null || _photoBase64!.isEmpty) return;
    final item = CategorizedPhotoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      source: _photoBase64!,
      category: _selectedCategory,
      caption: _captionCtrl.text.trim(),
      date: DateTime.now().toString().split(' ').first,
    );
    widget.onAdd(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Site Photo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt, size: 16),
                    label: const Text('CAMERA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library, size: 16),
                    label: const Text('GALLERY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1976D2), foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading) const CircularProgressIndicator(color: AppColors.border),
            if (!_loading && _photoBase64 != null)
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                child: Image.memory(base64Decode(_photoBase64!.split(',').last), fit: BoxFit.cover),
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Category Tag',
                labelStyle: const TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold, fontSize: 12),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) { if (val != null) setState(() => _selectedCategory = val); },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _captionCtrl,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Caption (Optional)',
                labelStyle: const TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold, fontSize: 12),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(
          onPressed: _photoBase64 != null ? _submit : null,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white),
          child: const Text('SAVE PHOTO', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
