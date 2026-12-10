import '../../../models/quotation.dart';
import 'gallery_room_design_line.dart';

class GroupedRoomWork {
  final String roomTitle;
  final double width;
  final double length;
  final String unitLabel;
  final double rate;
  final double totalAmount;
  final int firstIndex;
  final List<GalleryRoomDesignLine> designs;

  const GroupedRoomWork({
    required this.roomTitle,
    required this.width,
    required this.length,
    required this.unitLabel,
    this.rate = 0,
    required this.totalAmount,
    required this.firstIndex,
    required this.designs,
  });

  String get designsSummary => designs.map((d) => d.displayTag).join(' + ');

  static List<GroupedRoomWork> groupItems(List<QuotationItem> items) {
    final grouped = <String, List<QuotationItem>>{};
    final firstIdx = <String, int>{};
    for (int i = 0; i < items.length; i++) {
      final it = items[i];
      if (it.isHidden) continue;
      final title = it.roomNumber.trim().isNotEmpty ? 'Room ${it.roomNumber.trim()} - ${it.roomName.trim()}' : it.roomName.trim();
      final key = title.toLowerCase();
      grouped.putIfAbsent(key, () => []).add(it);
      firstIdx.putIfAbsent(key, () => i);
    }
    return grouped.entries.map((e) {
      final rows = e.value;
      final first = rows.first;
      final title = first.roomNumber.trim().isNotEmpty ? 'Room ${first.roomNumber.trim()} - ${first.roomName.trim()}' : first.roomName.trim();
      final unit = first.unit.toLowerCase().contains('ft') ? 'ft' : 'm';
      final dimRow = rows.firstWhere((r) => r.width > 0 && r.length > 0, orElse: () => first);
      final rateRow = rows.firstWhere((r) => r.rate > 0, orElse: () => first);
      final lines = GalleryRoomDesignLine.mergeAll(rows.expand(GalleryRoomDesignLine.extractFromItem));
      final total = rows.fold<double>(0, (s, r) => s + r.amount);
      return GroupedRoomWork(
        roomTitle: title,
        width: dimRow.width,
        length: dimRow.length,
        unitLabel: unit,
        rate: rateRow.rate,
        totalAmount: total,
        firstIndex: firstIdx[e.key] ?? 0,
        designs: lines,
      );
    }).toList();
  }
}
