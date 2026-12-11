export '../services/promo_banner_service.dart';

class PromoBannerModel {
  final String id, tag, title, subtitle;
  final String? actionText, targetUrl, imageUrl;
  final bool isActive;

  const PromoBannerModel({
    required this.id, required this.tag, required this.title, required this.subtitle,
    this.actionText, this.targetUrl, this.imageUrl, this.isActive = true,
  });

  Map<String, dynamic> toJson() => {'id': id, 'tag': tag, 'title': title, 'subtitle': subtitle, 'actionText': actionText, 'targetUrl': targetUrl, 'imageUrl': imageUrl, 'isActive': isActive};

  factory PromoBannerModel.fromJson(Map<String, dynamic> json) => PromoBannerModel(
        id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        tag: json['tag']?.toString() ?? 'PCM WAYANAD SPECIAL',
        title: json['title']?.toString() ?? 'New Project Offer',
        subtitle: json['subtitle']?.toString() ?? 'Track your ceiling progress in real-time.',
        actionText: json['actionText']?.toString(),
        targetUrl: json['targetUrl']?.toString(),
        imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString(),
        isActive: json['isActive'] as bool? ?? true,
      );

  PromoBannerModel copyWith({String? id, String? tag, String? title, String? subtitle, String? actionText, String? targetUrl, String? imageUrl, bool? isActive}) =>
      PromoBannerModel(id: id ?? this.id, tag: tag ?? this.tag, title: title ?? this.title, subtitle: subtitle ?? this.subtitle, actionText: actionText ?? this.actionText, targetUrl: targetUrl ?? this.targetUrl, imageUrl: imageUrl ?? this.imageUrl, isActive: isActive ?? this.isActive);
}
