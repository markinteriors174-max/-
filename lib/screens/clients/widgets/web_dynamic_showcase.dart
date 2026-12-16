import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../theme/app_theme.dart';

class WebDynamicShowcase extends StatelessWidget {
  const WebDynamicShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FirestoreSection(
          title: 'Customer Reviews & Ratings',
          collection: 'website_reviews',
          itemBuilder: (d) => _ReviewCard(data: d),
        ),
        _FirestoreSection(
          title: 'Before & After Work',
          collection: 'website_before_after',
          itemBuilder: (d) => _BeforeAfterCard(data: d),
        ),
        _FirestoreSection(
          title: 'Video Showcase',
          collection: 'website_videos',
          itemBuilder: (d) => _VideoCard(data: d),
        ),
      ],
    );
  }
}

class _FirestoreSection extends StatelessWidget {
  final String title;
  final String collection;
  final Widget Function(Map<String, dynamic>) itemBuilder;

  const _FirestoreSection({required this.title, required this.collection, required this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(collection).limit(6).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.docs.isEmpty) return const SizedBox.shrink();
        final docs = snap.data!.docs;
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.labelColor)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: docs.map((doc) => itemBuilder(doc.data() as Map<String, dynamic>)).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ReviewCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final stars = (data['rating'] as num?)?.toInt() ?? 5;
    return Container(
      width: 260,
      padding: const EdgeInsets.all(14),
      decoration: AppStyles.neumorphicDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: List.generate(stars.clamp(1, 5), (_) => const Icon(Icons.star, size: 15, color: Colors.amber))),
          const SizedBox(height: 6),
          Text(data['comment']?.toString() ?? '', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          Text('- ${data['name'] ?? 'Client'}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
        ],
      ),
    );
  }
}

class _BeforeAfterCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _BeforeAfterCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(12),
      decoration: AppStyles.neumorphicDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data['title']?.toString() ?? 'Project Transformation', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Before: ${data['beforeUrl'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          Text('After: ${data['afterUrl'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.resultGreen)),
        ],
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _VideoCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final url = data['url']?.toString() ?? '';
    return InkWell(
      onTap: () async {
        final uri = Uri.tryParse(url);
        if (uri != null && await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(12),
        decoration: AppStyles.neumorphicDecoration(),
        child: Row(
          children: [
            const Icon(Icons.play_circle_filled, color: Colors.red, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(data['title']?.toString() ?? 'Watch Video', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
