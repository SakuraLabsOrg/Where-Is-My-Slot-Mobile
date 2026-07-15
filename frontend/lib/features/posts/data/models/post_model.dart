import '../../domain/entities/post_entity.dart';

/// Parses the backend **Post** object.
class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.businessId,
    required super.text,
    super.image,
    super.tags,
    super.location,
    super.views,
    required super.createdAt,
    required super.updatedAt,
    super.businessName,
    super.businessLogo,
    super.businessVerified,
    super.isLiked,
    super.likesCount,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final businessJson = json['business'] as Map<String, dynamic>?;
    final bizName = businessJson?['name']?.toString() ?? '';
    final bizLogo = businessJson?['logo']?.toString();
    final bizVerified = businessJson?['isVerified'] as bool? ?? false;

    // Use fallback name from businessId if name is empty
    final displayName = bizName.isNotEmpty 
        ? bizName 
        : (json['businessId'] != null && json['businessId'].toString().length > 8
            ? 'Store #${json['businessId'].toString().substring(0, 6)}'
            : 'Store #${json['businessId'] ?? ''}');

    final parsedIsLiked = json['isLiked'] as bool? ?? false;
    final parsedLikesCount = json['likesCount'] is int
        ? json['likesCount'] as int
        : int.tryParse(json['likesCount']?.toString() ?? '') ?? 0;

    return PostModel(
      id: json['id']?.toString() ?? '',
      businessId: json['businessId']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      image: json['image']?.toString(),
      tags: json['tags'] is List
          ? (json['tags'] as List).map((e) => e.toString()).toList()
          : const [],
      location: json['location']?.toString(),
      views: json['views'] is int
          ? json['views'] as int
          : int.tryParse(json['views']?.toString() ?? '') ?? 0,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      businessName: displayName,
      businessLogo: bizLogo,
      businessVerified: bizVerified,
      isLiked: parsedIsLiked,
      likesCount: parsedLikesCount,
    );
  }

  static DateTime _parseDate(dynamic value) =>
      value != null ? DateTime.tryParse(value.toString()) ?? DateTime.now() : DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'businessId': businessId,
        'text': text,
        'image': image,
        'tags': tags,
        'location': location,
        'views': views,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isLiked': isLiked,
        'likesCount': likesCount,
      };
}
