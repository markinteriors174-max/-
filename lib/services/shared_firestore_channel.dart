import 'dart:async';
import 'offline_firestore_guard.dart';

class SharedStreamChannel<T> {
  final String key;
  final Stream<T> Function() _sourceBuilder;
  T? lastSnapshot;
  StreamSubscription<T>? _sub;
  Timer? _teardownTimer;
  Timer? _retryTimer;
  late final StreamController<T> controller;

  SharedStreamChannel(this.key, this._sourceBuilder) {
    controller = StreamController<T>.broadcast(
      onListen: _handleListen,
      onCancel: _handleCancel,
    );
  }

  void _handleListen() {
    _teardownTimer?.cancel();
    _teardownTimer = null;
    if (lastSnapshot != null && !controller.isClosed) {
      Future.microtask(() {
        if (!controller.isClosed && controller.hasListener && lastSnapshot != null) {
          controller.add(lastSnapshot as T);
        }
      });
    }
    if (_sub == null) _attach();
  }

  void _attach() {
    if (!OfflineFirestoreGuard.shouldAttemptCloud()) {
      _scheduleRetry();
      return;
    }
    _retryTimer?.cancel();
    _sub = _sourceBuilder().listen(
      (snap) {
        OfflineFirestoreGuard.recordSuccess();
        lastSnapshot = snap;
        if (!controller.isClosed && controller.hasListener) {
          controller.add(snap);
        }
      },
      onError: (Object err, StackTrace st) {
        OfflineFirestoreGuard.recordError(key, err);
        _sub?.cancel();
        _sub = null;
        if (!controller.isClosed && controller.hasListener && lastSnapshot != null) {
          controller.add(lastSnapshot as T);
        }
        _scheduleRetry();
      },
    );
  }

  void _scheduleRetry() {
    if (_retryTimer != null || !controller.hasListener || controller.isClosed) return;
    _retryTimer = Timer(const Duration(seconds: 26), () {
      _retryTimer = null;
      if (controller.hasListener && !controller.isClosed && _sub == null) {
        _attach();
      }
    });
  }

  void _handleCancel() {
    _teardownTimer?.cancel();
    _teardownTimer = Timer(const Duration(seconds: 3), () async {
      if (!controller.hasListener) {
        _retryTimer?.cancel();
        _retryTimer = null;
        final sub = _sub;
        _sub = null;
        await sub?.cancel();
      }
    });
  }
}
