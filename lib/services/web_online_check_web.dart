import 'dart:js_interop';

@JS('navigator.onLine')
external bool? get _navigatorOnLine;

bool isBrowserOnline() {
  try {
    return _navigatorOnLine ?? true;
  } catch (_) {
    return true;
  }
}
