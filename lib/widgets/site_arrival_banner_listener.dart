import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/navigation_provider.dart';
import '../screens/home/gallery/gallery_image_widget.dart';
import '../services/site_folder_focus_helper.dart';
import '../services/site_profile_arrival_notifier_service.dart';
import '../theme/app_theme.dart';

class SiteArrivalBannerListener extends StatefulWidget {
  final Widget child;
  const SiteArrivalBannerListener({super.key, required this.child});

  @override
  State<SiteArrivalBannerListener> createState() => _SiteArrivalBannerListenerState();
}

class _SiteArrivalBannerListenerState extends State<SiteArrivalBannerListener> {
  StreamSubscription<SiteArrivalAlert>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = SiteProfileArrivalNotifierService.instance.arrivals.listen((alert) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.border,
          duration: const Duration(seconds: 7),
          content: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                color: Colors.white12,
                child: alert.photoSource.isNotEmpty
                    ? GalleryImageWidget(source: alert.photoSource, fit: BoxFit.cover, iconSize: 20, cacheWidth: 120)
                    : const Icon(Icons.notifications_active, color: Colors.amber, size: 22),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(alert.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5)),
                Text(alert.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w700, fontSize: 11)),
              ]),
            ),
          ]),
          action: SnackBarAction(
            label: 'OPEN',
            textColor: Colors.amber,
            onPressed: () {
              if (!mounted) return;
              SiteFolderFocusHelper.focusUnit(alert.unitNumber);
              context.read<NavigationProvider>().setTab(1);
            },
          ),
        ),
      );
    });
  }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) => widget.child;
}
