import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class WebsiteManagerScreen extends StatefulWidget {
  const WebsiteManagerScreen({super.key});

  @override
  State<WebsiteManagerScreen> createState() => _WebsiteManagerScreenState();
}

class _WebsiteManagerScreenState extends State<WebsiteManagerScreen> {
  final _titleCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();
  String _section = 'website_reviews';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _detailCtrl.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    final t = _titleCtrl.text.trim();
    final d = _detailCtrl.text.trim();
    if (t.isEmpty || d.isEmpty) return;

    final data = switch (_section) {
      'website_reviews' => {'name': t, 'comment': d, 'rating': 5},
      'website_before_after' => {'title': t, 'beforeUrl': d, 'afterUrl': d},
      _ => {'title': t, 'url': d},
    };
    await FirebaseFirestore.instance.collection(_section).add(data);
    _titleCtrl.clear();
    _detailCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Website Manager')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: _section,
              decoration: AppStyles.inputDecoration('Section'),
              items: const [
                DropdownMenuItem(value: 'website_reviews', child: Text('Customer Reviews')),
                DropdownMenuItem(value: 'website_before_after', child: Text('Before & After')),
                DropdownMenuItem(value: 'website_videos', child: Text('Video Showcase')),
              ],
              onChanged: (v) => setState(() => _section = v ?? 'website_reviews'),
            ),
            const SizedBox(height: 10),
            TextField(controller: _titleCtrl, decoration: AppStyles.inputDecoration('Name / Title')),
            const SizedBox(height: 10),
            TextField(controller: _detailCtrl, decoration: AppStyles.inputDecoration('Comment / URL')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _addItem, child: const Text('Add to Website')),
            const Divider(height: 24),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection(_section).snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snap.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final m = docs[i].data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(m['name']?.toString() ?? m['title']?.toString() ?? ''),
                        subtitle: Text(m['comment']?.toString() ?? m['url']?.toString() ?? m['afterUrl']?.toString() ?? ''),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => docs[i].reference.delete(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
