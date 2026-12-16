import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../website_manager_service.dart';

class ReviewsManagerTab extends StatefulWidget {
  const ReviewsManagerTab({super.key});
  @override
  State<ReviewsManagerTab> createState() => _ReviewsManagerTabState();
}

class _ReviewsManagerTabState extends State<ReviewsManagerTab> {
  final _nameCtrl = TextEditingController(), _townCtrl = TextEditingController(), _textCtrl = TextEditingController();
  int _stars = 5;

  @override
  void dispose() { _nameCtrl.dispose(); _townCtrl.dispose(); _textCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Client Name', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(controller: _townCtrl, decoration: const InputDecoration(labelText: 'Wayanad Town', isDense: true, border: OutlineInputBorder()))),
        const SizedBox(width: 8),
        DropdownButton<int>(value: _stars, items: [5, 4, 3, 2, 1].map((s) => DropdownMenuItem(value: s, child: Text('$s ★'))).toList(), onChanged: (v) { if (v != null) setState(() => _stars = v); }),
      ]),
      const SizedBox(height: 8),
      TextField(controller: _textCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Testimonial', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 8),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
        onPressed: () async {
          if (_nameCtrl.text.trim().isEmpty || _textCtrl.text.trim().isEmpty) return;
          await WebsiteManagerService.addItem('website_reviews', {'name': _nameCtrl.text.trim(), 'town': _townCtrl.text.trim(), 'stars': _stars, 'text': _textCtrl.text.trim()});
          _nameCtrl.clear(); _townCtrl.clear(); _textCtrl.clear();
        },
        child: const Text('Publish Review'),
      ),
    ]);
  }
}

class EnquiriesAndWorkersTab extends StatefulWidget {
  const EnquiriesAndWorkersTab({super.key});
  @override
  State<EnquiriesAndWorkersTab> createState() => _EnquiriesAndWorkersTabState();
}

class _EnquiriesAndWorkersTabState extends State<EnquiriesAndWorkersTab> {
  final _idCtrl = TextEditingController(), _passCtrl = TextEditingController();

  @override
  void dispose() { _idCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      const Text('Create Worker Account (/#/worker)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.border)),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: TextField(controller: _idCtrl, decoration: const InputDecoration(labelText: 'Worker ID', isDense: true, border: OutlineInputBorder()))),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: _passCtrl, decoration: const InputDecoration(labelText: 'Password', isDense: true, border: OutlineInputBorder()))),
      ]),
      const SizedBox(height: 6),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white),
        onPressed: () async {
          if (_idCtrl.text.trim().isEmpty || _passCtrl.text.trim().isEmpty) return;
          await WebsiteManagerService.addItem('worker_accounts', {'id': _idCtrl.text.trim(), 'workerId': _idCtrl.text.trim(), 'password': _passCtrl.text.trim()});
          _idCtrl.clear(); _passCtrl.clear();
        },
        child: const Text('Save Worker Login'),
      ),
      const Divider(height: 20),
      const Text('Incoming Website Enquiries', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.border)),
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: WebsiteManagerService.streamCollection('site_meeting_requests'),
        builder: (_, snap) {
          final list = snap.data ?? const [];
          if (list.isEmpty) return const Padding(padding: EdgeInsets.all(8), child: Text('No enquiries yet.', style: TextStyle(fontSize: 11.5, color: Colors.black54)));
          return Column(children: list.map((e) => Card(child: ListTile(
            title: Text((e['clientName'] ?? e['name'] ?? 'Client').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
            subtitle: Text('${e['phone'] ?? ''} • ${e['location'] ?? e['note'] ?? ''}', style: const TextStyle(fontSize: 11)),
          ))).toList());
        },
      ),
    ]);
  }
}
