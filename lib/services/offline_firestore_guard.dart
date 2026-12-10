import 'package:flutter/foundation.dart';
import 'web_online_check_stub.dart'
    if (dart.library.js_interop) 'web_online_check_web.dart' as net;

class OfflineFirestoreGuard {
  static DateTime? _cooldownUntil;
  static DateTime? _lastLogAt;

  static bool get isOnline => net.isBrowserOnline();

  static bool shouldAttemptCloud() {
    if (!isOnline) return false;
    final until = _cooldownUntil;
    if (until != null && DateTime.now().isBefore(until)) {
      return false;
    }
    return true;
  }

  static void recordSuccess() {
    _cooldownUntil = null;
  }

  static void recordError(String source, Object error) {
    final now = DateTime.now();
    final msg = error.toString().toLowerCase();
    final isTransport = !isOnline ||
        msg.contains('unavailable') ||
        msg.contains('network') ||
        msg.contains('webchannel') ||
        msg.contains('offline') ||
        msg.contains('timeout') ||
        msg.contains('target id') ||
        msg.contains('already-exists');
    if (isTransport) {
      _cooldownUntil = now.add(const Duration(seconds: 25));
    }
    if (_lastLogAt == null || now.difference(_lastLogAt!).inSeconds >= 25) {
      _lastLogAt = now;
      if (kDebugMode) {
        debugPrint('OfflineFirestoreGuard ($source): $error');
      }
    }
  }
}
