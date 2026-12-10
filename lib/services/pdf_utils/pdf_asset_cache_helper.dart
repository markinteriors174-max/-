import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfAssetCacheHelper {
  static Set<String>? _manifestAssets;
  static Future<Set<String>>? _manifestFuture;
  static final Map<String, pw.MemoryImage?> _memoryImages = {};

  static Future<Set<String>> _getManifestAssets() {
    if (_manifestAssets != null) return Future.value(_manifestAssets);
    return _manifestFuture ??= _loadManifest();
  }

  static Future<Set<String>> _loadManifest() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return _manifestAssets = manifest.listAssets().toSet();
    } catch (_) {
      return _manifestAssets = const <String>{};
    }
  }

  static Future<pw.MemoryImage?> loadMemoryImage(
    String path, [
    String? fallbackPath,
  ]) async {
    final first = await _loadSingleCached(path);
    if (first != null) return first;
    if (fallbackPath != null && fallbackPath != path) {
      return _loadSingleCached(fallbackPath);
    }
    return null;
  }

  static Future<pw.MemoryImage?> _loadSingleCached(String path) async {
    if (_memoryImages.containsKey(path)) return _memoryImages[path];
    try {
      final manifest = await _getManifestAssets();
      // Skip bundle fetch if manifest already proves the asset is absent (prevents Web 404 logs).
      if (manifest.isNotEmpty && !manifest.contains(path)) {
        return _memoryImages[path] = null;
      }
      final data = await rootBundle.load(path);
      if (data.lengthInBytes > 0) {
        final img = pw.MemoryImage(data.buffer.asUint8List());
        return _memoryImages[path] = img;
      }
    } catch (_) {}
    return _memoryImages[path] = null;
  }

  static Future<String?> resolveExistingAssetPath(List<String> candidates) async {
    final manifest = await _getManifestAssets();
    if (manifest.isEmpty) return null;
    for (final path in candidates) {
      if (manifest.contains(path)) return path;
    }
    return null;
  }

  static void clearCacheForTesting() {
    _manifestAssets = null;
    _manifestFuture = null;
    _memoryImages.clear();
  }
}
