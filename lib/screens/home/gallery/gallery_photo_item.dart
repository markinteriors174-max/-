class GalleryPhotoItem {
  final String id;
  final String title;
  final String category;
  final String source;
  final bool isAsset;
  final String subtitle;
  final String roomName;
  final double? widthM;
  final double? lengthM;
  final String boardName;
  final String unitLabel;
  final double rate;
  final double amount;

  const GalleryPhotoItem({
    required this.id,
    required this.title,
    required this.category,
    required this.source,
    this.isAsset = false,
    this.subtitle = '',
    this.roomName = '',
    this.widthM,
    this.lengthM,
    this.boardName = '',
    this.unitLabel = 'm',
    this.rate = 0.0,
    this.amount = 0.0,
  });

  bool get hasMeters => widthM != null && lengthM != null && widthM! > 0 && lengthM! > 0;
  double get areaSqM => hasMeters ? widthM! * lengthM! : 0.0;
  String get meterSummary => hasMeters
      ? '${widthM!.toStringAsFixed(2)} $unitLabel × ${lengthM!.toStringAsFixed(2)} $unitLabel (${areaSqM.toStringAsFixed(2)} ${unitLabel == 'ft' ? 'sq.ft' : 'm²'})'
      : '';
  String get rateText => rate > 0 ? 'Rate: ₹${rate.toStringAsFixed(0)}/sq.ft' : '';
  String get priceText => amount > 0 ? 'Total: ₹${amount.toStringAsFixed(0)}' : '';

  Map<String, dynamic> toMap() => {
        'id': id, 'title': title, 'category': category, 'source': source,
        'isAsset': isAsset, 'subtitle': subtitle, 'roomName': roomName,
        'widthM': widthM, 'lengthM': lengthM, 'boardName': boardName,
        'unitLabel': unitLabel, 'rate': rate, 'amount': amount,
      };

  static double? _optNum(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

  factory GalleryPhotoItem.fromMap(Map<String, dynamic> map, String docId) {
    final room = (map['roomName'] ?? map['room'] ?? '').toString().trim();
    final board = (map['boardName'] ?? map['board'] ?? '').toString().trim();
    final unit = (map['unitLabel'] ?? map['unit'] ?? 'm').toString().trim();
    return GalleryPhotoItem(
      id: (map['id'] ?? docId).toString(),
      title: (map['title'] ?? (room.isNotEmpty ? room : 'Gallery Photo')).toString(),
      category: (map['category'] ?? 'Site Photos').toString(),
      source: (map['source'] ?? map['url'] ?? map['photoUrl'] ?? '').toString().trim(),
      isAsset: map['isAsset'] == true,
      subtitle: (map['subtitle'] ?? '').toString(),
      roomName: room,
      widthM: _optNum(map['widthM'] ?? map['width']),
      lengthM: _optNum(map['lengthM'] ?? map['length']),
      boardName: board,
      unitLabel: unit.isEmpty ? 'm' : unit,
      rate: _optNum(map['rate']) ?? 0.0,
      amount: _optNum(map['amount'] ?? map['totalAmount'] ?? map['total']) ?? 0.0,
    );
  }
}
