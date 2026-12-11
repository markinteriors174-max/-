import 'package:flutter/material.dart';
import '../../../widgets/pcm_photo_qr_contact_strip.dart';
import 'gallery_delete_helper.dart';
import 'gallery_image_widget.dart';
import 'gallery_photo_item.dart';
import 'gallery_share_action.dart';
import 'gallery_storage_helper.dart';
import 'gallery_watermark_overlay.dart';

class PhotoGalleryViewerScreen extends StatefulWidget {
  final List<GalleryPhotoItem> photos;
  final int initialIndex;
  const PhotoGalleryViewerScreen({super.key, required this.photos, required this.initialIndex});

  @override
  State<PhotoGalleryViewerScreen> createState() => _PhotoGalleryViewerScreenState();
}

class _PhotoGalleryViewerScreenState extends State<PhotoGalleryViewerScreen> {
  late final PageController _pageCtrl;
  late List<GalleryPhotoItem> _items;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _items = List<GalleryPhotoItem>.from(widget.photos);
    _currentIndex = widget.initialIndex.clamp(0, (_items.length - 1).clamp(0, 9999));
    _pageCtrl = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() { _pageCtrl.dispose(); super.dispose(); }

  void _goTo(int index) {
    if (index < 0 || index >= _items.length) return;
    _pageCtrl.animateToPage(index, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  Future<void> _handleDelete(GalleryPhotoItem item) async {
    final deleted = await GalleryDeleteHelper.confirmAndDelete(context, item);
    if (!deleted || !mounted) return;
    setState(() {
      _items.removeAt(_currentIndex);
      if (_items.isEmpty) { Navigator.pop(context); } else { _currentIndex = _currentIndex.clamp(0, _items.length - 1); }
    });
  }

  Widget _navArrow({required bool isLeft}) => Positioned(
        left: isLeft ? 8 : null, right: isLeft ? null : 8, top: 0, bottom: 90,
        child: Center(child: IconButton.filled(style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white), icon: Icon(isLeft ? Icons.chevron_left : Icons.chevron_right, size: 28), onPressed: () => _goTo(_currentIndex + (isLeft ? -1 : 1)))),
      );

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];
    final heading = item.roomName.isNotEmpty ? item.roomName : item.title;
    final details = [if (item.hasMeters) item.meterSummary, if (item.rate > 0) item.rateText, if (item.amount > 0) item.priceText, if (item.boardName.isNotEmpty) 'Board: ${item.boardName}', if (item.subtitle.isNotEmpty) item.subtitle];
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87, foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} / ${_items.length} • $heading', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), tooltip: 'Share Photo', onPressed: () => GalleryShareAction.run(context, item)),
          if (!GalleryStorageHelper.isBuiltInAsset(item)) IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Delete Photo', onPressed: () => _handleDelete(item)),
        ],
      ),
      body: Stack(children: [
        PageView.builder(
          controller: _pageCtrl, itemCount: _items.length,
          onPageChanged: (i) => setState(() => _currentIndex = i),
          itemBuilder: (_, i) => InteractiveViewer(
            minScale: 0.8, maxScale: 4.0,
            child: Stack(fit: StackFit.expand, children: [Center(child: GalleryImageWidget(source: _items[i].source, isAsset: _items[i].isAsset, fit: BoxFit.contain, iconSize: 64)), const GalleryWatermarkOverlay(compact: false)]),
          ),
        ),
        if (_currentIndex > 0) _navArrow(isLeft: true),
        if (_currentIndex < _items.length - 1) _navArrow(isLeft: false),
        Positioned(
          left: 0, right: 0, bottom: 0,
          child: Container(
            color: Colors.black.withValues(alpha: 0.8), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(heading, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              if (details.isNotEmpty) ...[const SizedBox(height: 2), Text(details.join(' • '), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.amber, fontSize: 12))],
              const SizedBox(height: 6), const PcmPhotoQrContactStrip(compact: false),
            ])),
          ),
        ),
      ]),
    );
  }
}
