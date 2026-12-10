import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../services/offline_firestore_guard.dart';

class GalleryImageWidget extends StatelessWidget {
  final String source;
  final bool isAsset;
  final BoxFit fit;
  final double iconSize;
  final int? cacheWidth;

  const GalleryImageWidget({super.key, required this.source, this.isAsset = false, this.fit = BoxFit.cover, this.iconSize = 32, this.cacheWidth});

  Uint8List? _decodeDataUri(String raw) {
    try {
      final idx = raw.indexOf(',');
      if (idx == -1) return null;
      return base64Decode(raw.substring(idx + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _fallback() => Container(color: const Color(0xFF2B2118), alignment: Alignment.center, child: Icon(Icons.photo_library_outlined, color: Colors.amber.shade200, size: iconSize));

  @override
  Widget build(BuildContext context) {
    final trimmed = source.trim();
    if (trimmed.isEmpty || trimmed.startsWith('blob:')) return _fallback();
    if (isAsset || trimmed.startsWith('assets/')) {
      return Image.asset(trimmed, fit: fit, cacheWidth: cacheWidth, errorBuilder: (_, __, ___) => _fallback());
    }
    if (trimmed.startsWith('data:image')) {
      final bytes = _decodeDataUri(trimmed);
      if (bytes == null || bytes.isEmpty) return _fallback();
      return Image.memory(bytes, fit: fit, cacheWidth: cacheWidth, errorBuilder: (_, __, ___) => _fallback());
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      if (kIsWeb && !OfflineFirestoreGuard.isOnline) return _fallback();
      return Image.network(trimmed, fit: fit, cacheWidth: cacheWidth, errorBuilder: (_, __, ___) => _fallback());
    }
    return _fallback();
  }
}
