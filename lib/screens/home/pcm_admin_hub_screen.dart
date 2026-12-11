import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pcm_wayanad/models/banner_ad_item.dart';
import 'package:pcm_wayanad/services/banner_ad_service.dart';
import '../settings/notification_sound_settings_card.dart';
import 'widgets/admin_banner_section.dart';

class PcmAdminHubScreen extends StatefulWidget {
  const PcmAdminHubScreen({super.key});

  @override
  State<PcmAdminHubScreen> createState() => _PcmAdminHubScreenState();
}

class _PcmAdminHubScreenState extends State<PcmAdminHubScreen> {
  List<BannerAdItem> _banners = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await BannerAdService.instance.loadBanners();
    if (mounted) {
      setState(() {
        _banners = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAdd(BannerAdItem item, Uint8List? bytes, String? fileName) async {
    setState(() => _banners.add(item));
    await BannerAdService.instance.addBanner(item, mediaBytes: bytes, fileName: fileName);
  }

  Future<void> _handleDelete(String id) async {
    setState(() => _banners.removeWhere((b) => b.id == id));
    await BannerAdService.instance.deleteBanner(id);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(title: const Text('PCM ADMIN HUB')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          AdminBannerSection(
            banners: _banners,
            onAddBanner: _handleAdd,
            onDeleteBanner: _handleDelete,
          ),
          const SizedBox(height: 12),
          const NotificationSoundSettingsCard(),
        ],
      ),
    );
  }
}
