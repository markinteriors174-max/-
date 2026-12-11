import 'client_site_photo_entry.dart';

class SiteRoomPhotoGroup {
  final String roomKey;
  final String roomTitle;
  final ClientSitePhotoEntry latest;
  final List<ClientSitePhotoEntry> versions;

  const SiteRoomPhotoGroup({
    required this.roomKey,
    required this.roomTitle,
    required this.latest,
    required this.versions,
  });
}

class ClientSitePhotoGroupHelper {
  static String normalizeRoomKey(String raw) {
    var s = raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
    s = s.replaceAllMapped(RegExp(r'^(room\s*\d+)\s*[-–:]\s*'), (m) => '${m[1]} - ');
    return s.isEmpty ? 'site room' : s;
  }

  static String _baseRoomName(String normalized) =>
      normalized.replaceFirst(RegExp(r'^room\s*\d+\s*-\s*'), '').trim();

  static String _roomNumber(String normalized) =>
      RegExp(r'^room\s*(\d+)\s*-').firstMatch(normalized)?.group(1) ?? '';

  static String _contentSignature(ClientSitePhotoEntry e, String canonicalKey) {
    final designSig = e.designs.map((d) => '${d.label}:${d.rate.toStringAsFixed(0)}').join('|');
    return '$canonicalKey|${e.width.toStringAsFixed(2)}|${e.length.toStringAsFixed(2)}|${e.rate.toStringAsFixed(2)}|${e.amount.toStringAsFixed(2)}|$designSig|${e.source.hashCode}';
  }

  static List<SiteRoomPhotoGroup> groupByRoom(List<ClientSitePhotoEntry> entries) {
    final numberedByBase = <String, Set<String>>{};
    for (final e in entries) {
      final norm = normalizeRoomKey(e.roomName);
      final numPart = _roomNumber(norm);
      if (numPart.isNotEmpty) numberedByBase.putIfAbsent(_baseRoomName(norm), () => {}).add(numPart);
    }

    final map = <String, List<ClientSitePhotoEntry>>{};
    final seenExact = <String>{};
    for (final e in entries) {
      final norm = normalizeRoomKey(e.roomName);
      final base = _baseRoomName(norm);
      final nums = numberedByBase[base] ?? const {};
      final canonicalKey = (nums.length <= 1 && base.isNotEmpty) ? base : norm;
      if (!seenExact.add(_contentSignature(e, canonicalKey))) continue;
      map.putIfAbsent(canonicalKey, () => []).add(e);
    }

    return map.entries.map((kv) {
      final list = kv.value;
      final preferredTitle = list.map((e) => e.roomName.trim()).firstWhere(
            (n) => RegExp(r'^room\s*\d+\s*[-–:]', caseSensitive: false).hasMatch(n),
            orElse: () => list.first.roomName.trim().isNotEmpty ? list.first.roomName.trim() : 'Site Room',
          );
      return SiteRoomPhotoGroup(roomKey: kv.key, roomTitle: preferredTitle, latest: list.first, versions: list);
    }).toList();
  }

  static List<ClientSitePhotoEntry> versionsForRoom(List<ClientSitePhotoEntry> entries, String roomName) {
    for (final g in groupByRoom(entries)) {
      if (normalizeRoomKey(g.roomTitle) == normalizeRoomKey(roomName) || g.roomKey == _baseRoomName(normalizeRoomKey(roomName))) {
        return g.versions;
      }
    }
    return const [];
  }

  static double computeFrontTotal(List<SiteRoomPhotoGroup> groups) =>
      groups.fold<double>(0.0, (s, g) => s + g.latest.amount);
}
