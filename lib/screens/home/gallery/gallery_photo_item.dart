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
  });

  bool get hasMeters => widthM != null && lengthM != null && widthM! > 0 && lengthM! > 0;
  double get areaSqM => hasMeters ? widthM! * lengthM! : 0.0;
  String get meterSummary => hasMeters
      ? '${widthM!.toStringAsFixed(2)} m × ${lengthM!.toStringAsFixed(2)} m (${areaSqM.toStringAsFixed(2)} m²)'
      : '';

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'source': source,
        'isAsset': isAsset,
        'subtitle': subtitle,
        'roomName': roomName,
        'widthM': widthM,
        'lengthM': lengthM,
        'boardName': boardName,
      };

  factory GalleryPhotoItem.fromMap(Map<String, dynamic> map, String docId) {
    final room = (map['roomName'] ?? map['room'] ?? '').toString().trim();
    final board = (map['boardName'] ?? map['board'] ?? '').toString().trim();
    return GalleryPhotoItem(
      id: (map['id'] ?? docId).toString(),
      title: (map['title'] ?? (room.isNotEmpty ? room : 'Gallery Photo')).toString(),
      category: (map['category'] ?? 'Site Photos').toString(),
      source: (map['source'] ?? map['url'] ?? map['photoUrl'] ?? '').toString().trim(),
      isAsset: map['isAsset'] == true,
      subtitle: (map['subtitle'] ?? '').toString(),
      roomName: room,
      widthM: (map['widthM'] as num?)?.toDouble(),
      lengthM: (map['lengthM'] as num?)?.toDouble(),
      boardName: board,
    );
  }
}
