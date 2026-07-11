import '../../domain/entities/post_entity.dart';

class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.businessId,
    required super.businessName,
    required super.businessLogoUrl,
    required List<String> super.mediaUrls,
    required super.caption,
    required List<String> super.hashtags,
    required List<String> super.mentions,
    super.location,
    required super.postType,
    super.likesCount,
    super.isLiked,
    required super.createdAt,
    super.scheduledPublishTime,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String? ?? '',
      businessId: json['business_id'] as String? ?? '',
      businessName: json['business_name'] as String? ?? '',
      businessLogoUrl: json['business_logo_url'] as String? ?? '',
      mediaUrls: (json['media_urls'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      caption: json['caption'] as String? ?? '',
      hashtags: (json['hashtags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      mentions: (json['mentions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      location: json['location'] as String?,
      postType: _parsePostType(json['post_type'] as String?),
      likesCount: json['likes_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      scheduledPublishTime: json['scheduled_publish_time'] != null
          ? DateTime.parse(json['scheduled_publish_time'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'business_name': businessName,
      'business_logo_url': businessLogoUrl,
      'media_urls': mediaUrls,
      'caption': caption,
      'hashtags': hashtags,
      'mentions': mentions,
      'location': location,
      'post_type': postType.name,
      'likes_count': likesCount,
      'is_liked': isLiked,
      'created_at': createdAt.toIso8601String(),
      'scheduled_publish_time': scheduledPublishTime?.toIso8601String(),
    };
  }

  static PostType _parsePostType(String? type) {
    if (type == null) return PostType.normal;
    return PostType.values.firstWhere(
      (e) => e.name == type.toLowerCase(),
      orElse: () => PostType.normal,
    );
  }

  factory PostModel.fromEntity(PostEntity entity) {
    return PostModel(
      id: entity.id,
      businessId: entity.businessId,
      businessName: entity.businessName,
      businessLogoUrl: entity.businessLogoUrl,
      mediaUrls: entity.mediaUrls,
      caption: entity.caption,
      hashtags: entity.hashtags,
      mentions: entity.mentions,
      location: entity.location,
      postType: entity.postType,
      likesCount: entity.likesCount,
      isLiked: entity.isLiked,
      createdAt: entity.createdAt,
      scheduledPublishTime: entity.scheduledPublishTime,
    );
  }
}
