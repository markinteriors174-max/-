import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../theme/app_theme.dart';
import '../../home/gallery/gallery_image_compressor.dart';
import '../../home/gallery/gallery_image_widget.dart';
import '../website_manager_service.dart';

class CatalogUploaderTab extends StatefulWidget {
  const CatalogUploaderTab({super.key});
  @override
  State<CatalogUploaderTab> createState() => _CatalogUploaderTabState();
}

class _CatalogUploaderTabState extends State<CatalogUploaderTab> {
  final _titleCtrl = TextEditingController(), _rateCtrl = TextEditingController();
  String _category = 'Plain';
  Uint8List? _bytes;

  @override
  void dispose() { _titleCtrl.dispose(); _rateCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Design Title', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(labelText: 'Category', isDense: true, border: OutlineInputBorder()),
          items: const ['Plain', 'Cove', 'Center Design', 'WPC/Louver'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) { if (v != null) setState(() => _category = v); },
        )),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: _rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate / sq.ft (₹)', isDense: true, border: OutlineInputBorder()))),
      ]),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () async {
          final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
          if (f != null) { final b = await f.readAsBytes(); setState(() => _bytes = b); }
        },
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(_bytes == null ? 'Pick Ceiling Photo' : 'Photo Selected ✓'),
      ),
      const SizedBox(height: 8),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
        onPressed: () async {
          if (_bytes == null || _titleCtrl.text.trim().isEmpty) return;
          final uri = await GalleryImageCompressor.compressToDataUri(_bytes!);
          await WebsiteManagerService.addItem('design_catalog', {'title': _titleCtrl.text.trim(), 'category': _category, 'rate': double.tryParse(_rateCtrl.text.trim()) ?? 0, 'imageUrl': uri});
          _titleCtrl.clear(); _rateCtrl.clear(); setState(() => _bytes = null);
        },
        child: const Text('Publish to Website Catalog'),
      ),
    ]);
  }
}

class BeforeAfterUploaderTab extends StatefulWidget {
  const BeforeAfterUploaderTab({super.key});
  @override
  State<BeforeAfterUploaderTab> createState() => _BeforeAfterUploaderTabState();
}

class _BeforeAfterUploaderTabState extends State<BeforeAfterUploaderTab> {
  final _titleCtrl = TextEditingController();
  Uint8List? _before, _after;

  @override
  void dispose() { _titleCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Room / Project Title', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () async { final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75); if (f != null) { final b = await f.readAsBytes(); setState(() => _before = b); } }, child: Text(_before == null ? 'Pick Before' : 'Before ✓'))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(onPressed: () async { final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75); if (f != null) { final b = await f.readAsBytes(); setState(() => _after = b); } }, child: Text(_after == null ? 'Pick After' : 'After ✓'))),
      ]),
      const SizedBox(height: 8),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
        onPressed: () async {
          if (_before == null || _after == null) return;
          final bUri = await GalleryImageCompressor.compressToDataUri(_before!);
          final aUri = await GalleryImageCompressor.compressToDataUri(_after!);
          await WebsiteManagerService.addItem('website_before_after', {'title': _titleCtrl.text.trim().isEmpty ? 'Room Transformation' : _titleCtrl.text.trim(), 'beforeUrl': bUri, 'afterUrl': aUri});
          _titleCtrl.clear(); setState(() { _before = null; _after = null; });
        },
        child: const Text('Publish Before & After'),
      ),
      const SizedBox(height: 10),
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: WebsiteManagerService.streamCollection('website_before_after'),
        builder: (_, snap) {
          final list = snap.data ?? const [];
          return Column(children: list.map((e) => Card(child: ListTile(
            leading: SizedBox(width: 40, height: 40, child: GalleryImageWidget(source: (e['afterUrl'] ?? '').toString(), fit: BoxFit.cover, iconSize: 18)),
            title: Text((e['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
            trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => WebsiteManagerService.deleteItem('website_before_after', e['id'].toString())),
          ))).toList());
        },
      ),
    ]);
  }
}
