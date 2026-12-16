import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'tabs/catalog_and_before_after_tabs.dart';
import 'tabs/offers_and_videos_tabs.dart';
import 'tabs/reviews_and_enquiries_tabs.dart';

class WebsiteManagerScreen extends StatelessWidget {
  const WebsiteManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('WEBSITE MANAGER', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.white)),
          backgroundColor: AppColors.border,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.amber,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(text: 'Offers'),
              Tab(text: 'Catalog'),
              Tab(text: 'Before/After'),
              Tab(text: 'Videos'),
              Tab(text: 'Reviews'),
              Tab(text: 'Enquiries & Workers'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            OffersManagerTab(),
            CatalogUploaderTab(),
            BeforeAfterUploaderTab(),
            VideoLinksManagerTab(),
            ReviewsManagerTab(),
            EnquiriesAndWorkersTab(),
          ],
        ),
      ),
    );
  }
}
