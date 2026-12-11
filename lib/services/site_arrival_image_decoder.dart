import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'offline_firestore_guard.dart';

class SiteArrivalImageDecoder {
  static Future<Uint8List?> decodeToBytes(String source) async {
    final s = source.trim();
    if (s.isEmpty || s.startsWith('blob:')) return null;
    try {
      if (s.startsWith('data:image')) {
        final idx = s.indexOf(',');
        if (idx != -1) return base64Decode(s.substring(idx + 1));
      }
      if ((s.startsWith('http://') || s.startsWith('https://')) && OfflineFirestoreGuard.shouldAttemptCloud()) {
        final resp = await http.get(Uri.parse(s)).timeout(const Duration(seconds: 4));
        if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) return Uint8List.fromList(resp.bodyBytes);
      }
    } catch (_) {}
    return null;
  }
}
