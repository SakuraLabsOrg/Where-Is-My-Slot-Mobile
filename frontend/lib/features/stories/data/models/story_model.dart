import '../../domain/entities/story_entity.dart';

class StoryModel extends StoryEntity {
  const StoryModel({
    required super.id,
    required super.businessId,
    required super.businessName,
    required super.businessLogoUrl,
    required super.mediaUrl,
    required super.mediaType,
    super.textContent,
    super.ctaUrl,
    super.ctaLabel,
    super.viewsCount,
    super.likesCount,
    super.isLiked,
    required super.createdAt,
    required super.expiryTime,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] as String? ?? '',
      businessId: json['business_id'] as String? ?? '',
      businessName: json['business_name'] as String? ?? '',
      businessLogoUrl: json['business_logo_url'] as String? ?? '',
      mediaUrl: json['media_url'] as String? ?? '',
      mediaType: _parseMediaType(json['media_type'] as String?),
      textContent: json['text_content'] as String?,
      ctaUrl: json['cta_url'] as String?,
      ctaLabel: json['cta_label'] as String?,
      viewsCount: json['views_count'] as int? ?? 0,
      likesCount: json['likes_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      expiryTime: DateTime.parse(json['expiry_time'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'business_name': businessName,
      'business_logo_url': businessLogoUrl,
      'media_url': mediaUrl,
      'media_type': mediaType.name,
      'text_content': textContent,
      'cta_url': ctaUrl,
      'cta_label': ctaLabel,
      'views_count': viewsCount,
      'likes_count': likesCount,
      'is_liked': isLiked,
      'created_at': createdAt.toIso8601String(),
      'expiry_time': expiryTime.toIso8601String(),
    };
  }

  static StoryMediaType _parseMediaType(String? type) {
    if (type == null) return StoryMediaType.image;
    return StoryMediaType.values.firstWhere(
      (e) => e.name == type.toLowerCase(),
      orElse: () => StoryMediaType.image,
    );
  }

  factory StoryModel.fromEntity(StoryEntity entity) {
    return StoryModel(
      id: entity.id,
      businessId: entity.businessId,
      businessName: entity.businessName,
      businessLogoUrl: entity.businessLogoUrl,
      mediaUrl: entity.mediaUrl,
      mediaType: entity.mediaType,
      textContent: entity.textContent,
      ctaUrl: entity.ctaUrl,
      ctaLabel: entity.ctaLabel,
      viewsCount: entity.viewsCount,
      likesCount: entity.likesCount,
      isLiked: entity.isLiked,
      createdAt: entity.createdAt,
      expiryTime: entity.expiryTime,
    );
  }
}
