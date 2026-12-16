import 'dart:convert';

class SqliteRowSanitizer {
  static Map<String, dynamic> sanitize(
    Map<String, dynamic> raw, {
    bool forUpdate = false,
  }) {
    final out = <String, dynamic>{};
    for (final entry in raw.entries) {
      if (forUpdate && entry.key == 'id') continue;
      final v = entry.value;
      if (v is bool) {
        out[entry.key] = v ? 1 : 0;
      } else if (v is DateTime) {
        out[entry.key] = v.toIso8601String();
      } else if (v is Map || v is List) {
        out[entry.key] = jsonEncode(v);
      } else {
        out[entry.key] = v;
      }
    }
    return out;
  }
}
