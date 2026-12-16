import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../website_manager_service.dart';

class OffersManagerTab extends StatefulWidget {
  const OffersManagerTab({super.key});
  @override
  State<OffersManagerTab> createState() => _OffersManagerTabState();
}

class _OffersManagerTabState extends State<OffersManagerTab> {
  final _titleCtrl = TextEditingController(), _descCtrl = TextEditingController();

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Offer Title (e.g. Onam 15% Off)', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      TextField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Offer Details', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
        onPressed: () async {
          if (_titleCtrl.text.trim().isEmpty) return;
          await WebsiteManagerService.addItem('website_offers', {'title': _titleCtrl.text.trim(), 'description': _descCtrl.text.trim(), 'isActive': true});
          _titleCtrl.clear(); _descCtrl.clear();
        },
        icon: const Icon(Icons.local_offer, size: 16), label: const Text('Publish Offer to Website'),
      ),
      const SizedBox(height: 12),
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: WebsiteManagerService.streamCollection('website_offers'),
        builder: (_, snap) {
          final items = snap.data ?? const [];
          return Column(children: items.map((o) => Card(child: ListTile(
            title: Text((o['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: Text((o['description'] ?? '').toString(), style: const TextStyle(fontSize: 11.5)),
            trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => WebsiteManagerService.deleteItem('website_offers', o['id'].toString())),
          ))).toList());
        },
      ),
    ]);
  }
}

class VideoLinksManagerTab extends StatefulWidget {
  const VideoLinksManagerTab({super.key});
  @override
  State<VideoLinksManagerTab> createState() => _VideoLinksManagerTabState();
}

class _VideoLinksManagerTabState extends State<VideoLinksManagerTab> {
  final _titleCtrl = TextEditingController(), _urlCtrl = TextEditingController();

  @override
  void dispose() { _titleCtrl.dispose(); _urlCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Video Title', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      TextField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'YouTube / Instagram Video URL', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
        onPressed: () async {
          if (_titleCtrl.text.trim().isEmpty || _urlCtrl.text.trim().isEmpty) return;
          await WebsiteManagerService.addItem('website_videos', {'title': _titleCtrl.text.trim(), 'url': _urlCtrl.text.trim()});
          _titleCtrl.clear(); _urlCtrl.clear();
        },
        icon: const Icon(Icons.video_library, size: 16), label: const Text('Add Video to Website'),
      ),
      const SizedBox(height: 12),
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: WebsiteManagerService.streamCollection('website_videos'),
        builder: (_, snap) {
          final items = snap.data ?? const [];
          return Column(children: items.map((v) => Card(child: ListTile(
            title: Text((v['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: Text((v['url'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
            trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => WebsiteManagerService.deleteItem('website_videos', v['id'].toString())),
          ))).toList());
        },
      ),
    ]);
  }
}
