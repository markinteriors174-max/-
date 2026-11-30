class BannerAdItem {
  final String id;
  final String mediaType; // 'image' or 'video'
  final String mediaUrl;
  final double discountPercent;
  final String title;
  final String subtitle;
  final bool isActive;

  const BannerAdItem({
    required this.id,
    required this.mediaType,
    required this.mediaUrl,
    required this.discountPercent,
    required this.title,
    required this.subtitle,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'mediaType': mediaType,
        'mediaUrl': mediaUrl,
        'discountPercent': discountPercent,
        'title': title,
        'subtitle': subtitle,
        'isActive': isActive,
      };

  factory BannerAdItem.fromMap(String id, Map<String, dynamic> map) => BannerAdItem(
        id: map['id'] as String? ?? id,
        mediaType: (map['mediaType'] as String?) ?? 'image',
        mediaUrl: (map['mediaUrl'] as String?) ?? '',
        discountPercent: (map['discountPercent'] as num?)?.toDouble() ?? 0,
        title: (map['title'] as String?) ?? '',
        subtitle: (map['subtitle'] as String?) ?? '',
        isActive: (map['isActive'] as bool?) ?? true,
      );
}
