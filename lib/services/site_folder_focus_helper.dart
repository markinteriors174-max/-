import 'package:flutter/foundation.dart';

class SiteFolderFocusHelper {
  static final ValueNotifier<String?> pendingUnit = ValueNotifier<String?>(null);

  static void focusUnit(String unitNumber) {
    final clean = unitNumber.trim();
    if (clean.isEmpty) return;
    pendingUnit.value = clean;
  }

  static void clear() {
    pendingUnit.value = null;
  }
}
