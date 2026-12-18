class CategorizedPhotoItem {
  final String id;
  final String source; // Base64 or image path/URL
  final String category; // 'Before', 'Framing', 'Finishing'
  final String caption;
  final String date;

  CategorizedPhotoItem({
    required this.id,
    required this.source,
    required this.category,
    required this.caption,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'source': source,
        'category': category,
        'caption': caption,
        'date': date,
      };

  factory CategorizedPhotoItem.fromMap(Map<String, dynamic> map) => CategorizedPhotoItem(
        id: map['id']?.toString() ?? '',
        source: map['source']?.toString() ?? '',
        category: map['category']?.toString() ?? 'Before',
        caption: map['caption']?.toString() ?? '',
        date: map['date']?.toString() ?? '',
      );
}
