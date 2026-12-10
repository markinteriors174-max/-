import '../../../models/quotation.dart';

class GalleryRoomDesignLine {
  final String label;
  final String detail;
  final double rate;
  final double amount;

  const GalleryRoomDesignLine({required this.label, this.detail = '', this.rate = 0, this.amount = 0});

  Map<String, dynamic> toMap() => {'label': label, 'detail': detail, 'rate': rate, 'amount': amount};

  factory GalleryRoomDesignLine.fromMap(Map<String, dynamic> m) => GalleryRoomDesignLine(
        label: (m['label'] ?? m['name'] ?? '').toString(),
        detail: (m['detail'] ?? '').toString(),
        rate: (m['rate'] as num?)?.toDouble() ?? 0,
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
      );

  static String normalizeLabel(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return 'Plain Ceiling';
    if (lower.contains('plain')) return 'Plain Ceiling';
    if (lower.contains('cove')) return 'Cove Design';
    if (lower.contains('center') || lower.contains('central') || lower.contains('round') || lower.contains('square')) return 'Center Design';
    return raw.trim();
  }

  String get displayTag {
    if (rate <= 0) return label;
    final r = rate % 1 == 0 ? rate.toStringAsFixed(0) : rate.toStringAsFixed(2);
    return '$label @ ₹$r';
  }

  static List<GalleryRoomDesignLine> extractFromItem(QuotationItem it) {
    final u = it.unit.toLowerCase().contains('ft') ? 'ft' : 'm';
    final dims = (it.width > 0 && it.length > 0) ? '${it.width.toStringAsFixed(2)}×${it.length.toStringAsFixed(2)} $u' : '';
    final mainLabel = normalizeLabel(it.ceilingType.isNotEmpty ? it.ceilingType : it.designName);
    final lines = <GalleryRoomDesignLine>[GalleryRoomDesignLine(label: mainLabel, detail: dims, rate: it.rate, amount: it.amount)];
    if (it.hasCove || it.coveRft > 0 || it.coveRate > 0) {
      final det = it.coveRft > 0 ? '${it.coveRft.toStringAsFixed(1)} RFT' : (it.coveWidth > 0 ? '${it.coveWidth.toStringAsFixed(2)}×${it.coveLength.toStringAsFixed(2)}' : '');
      if (!lines.any((l) => l.label == 'Cove Design')) lines.add(GalleryRoomDesignLine(label: 'Cove Design', detail: det, rate: it.coveRate));
    }
    if (it.hasCentralDesign || it.centralArea > 0 || it.centralRate > 0) {
      final det = it.centralArea > 0 ? '${it.centralArea.toStringAsFixed(1)} sq.ft' : (it.centralWidth > 0 ? '${it.centralWidth.toStringAsFixed(2)}×${it.centralLength.toStringAsFixed(2)}' : '');
      if (!lines.any((l) => l.label == 'Center Design')) lines.add(GalleryRoomDesignLine(label: 'Center Design', detail: det, rate: it.centralRate));
    }
    return lines;
  }

  static List<GalleryRoomDesignLine> mergeAll(Iterable<GalleryRoomDesignLine> raw) {
    final map = <String, GalleryRoomDesignLine>{};
    for (final d in raw) {
      if (d.label.trim().isEmpty) continue;
      final ex = map[d.label];
      if (ex == null) {
        map[d.label] = d;
      } else {
        map[d.label] = GalleryRoomDesignLine(label: d.label, detail: ex.detail.isNotEmpty ? ex.detail : d.detail, rate: ex.rate > 0 ? ex.rate : d.rate, amount: ex.amount + d.amount);
      }
    }
    return map.values.toList();
  }
}
