import 'package:equatable/equatable.dart';

enum PostType { normal, offer, announcement, event, product, service }

class PostEntity extends Equatable {
  final String id;
  final String businessId;
  final String businessName;
  final String businessLogoUrl;
  final List<String> mediaUrls;
  final String caption;
  final List<String> hashtags;
  final List<String> mentions;
  final String? location;
  final PostType postType;
  final int likesCount;
  final bool isLiked;
  final DateTime createdAt;
  final DateTime? scheduledPublishTime;

  const PostEntity({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.businessLogoUrl,
    required this.mediaUrls,
    required this.caption,
    required this.hashtags,
    required this.mentions,
    this.location,
    required this.postType,
    this.likesCount = 0,
    this.isLiked = false,
    required this.createdAt,
    this.scheduledPublishTime,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        businessName,
        businessLogoUrl,
        mediaUrls,
        caption,
        hashtags,
        mentions,
        location,
        postType,
        likesCount,
        isLiked,
        createdAt,
        scheduledPublishTime,
      ];

  PostEntity copyWith({
    String? id,
    String? businessId,
    String? businessName,
    String? businessLogoUrl,
    List<String>? mediaUrls,
    String? caption,
    List<String>? hashtags,
    List<String>? mentions,
    String? location,
    PostType? postType,
    int? likesCount,
    bool? isLiked,
    DateTime? createdAt,
    DateTime? scheduledPublishTime,
  }) {
    return PostEntity(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      businessName: businessName ?? this.businessName,
      businessLogoUrl: businessLogoUrl ?? this.businessLogoUrl,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      caption: caption ?? this.caption,
      hashtags: hashtags ?? this.hashtags,
      mentions: mentions ?? this.mentions,
      location: location ?? this.location,
      postType: postType ?? this.postType,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt ?? this.createdAt,
      scheduledPublishTime: scheduledPublishTime ?? this.scheduledPublishTime,
    );
  }
}
