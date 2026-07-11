import 'package:equatable/equatable.dart';

enum StoryMediaType { image, video, text, offer, flashSale }

class StoryEntity extends Equatable {
  final String id;
  final String businessId;
  final String businessName;
  final String businessLogoUrl;
  final String mediaUrl;
  final StoryMediaType mediaType;
  final String? textContent;
  final String? ctaUrl;
  final String? ctaLabel;
  final int viewsCount;
  final int likesCount;
  final bool isLiked;
  final DateTime createdAt;
  final DateTime expiryTime;

  const StoryEntity({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.businessLogoUrl,
    required this.mediaUrl,
    required this.mediaType,
    this.textContent,
    this.ctaUrl,
    this.ctaLabel,
    this.viewsCount = 0,
    this.likesCount = 0,
    this.isLiked = false,
    required this.createdAt,
    required this.expiryTime,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        businessName,
        businessLogoUrl,
        mediaUrl,
        mediaType,
        textContent,
        ctaUrl,
        ctaLabel,
        viewsCount,
        likesCount,
        isLiked,
        createdAt,
        expiryTime,
      ];

  StoryEntity copyWith({
    String? id,
    String? businessId,
    String? businessName,
    String? businessLogoUrl,
    String? mediaUrl,
    StoryMediaType? mediaType,
    String? textContent,
    String? ctaUrl,
    String? ctaLabel,
    int? viewsCount,
    int? likesCount,
    bool? isLiked,
    DateTime? createdAt,
    DateTime? expiryTime,
  }) {
    return StoryEntity(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      businessName: businessName ?? this.businessName,
      businessLogoUrl: businessLogoUrl ?? this.businessLogoUrl,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      textContent: textContent ?? this.textContent,
      ctaUrl: ctaUrl ?? this.ctaUrl,
      ctaLabel: ctaLabel ?? this.ctaLabel,
      viewsCount: viewsCount ?? this.viewsCount,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt ?? this.createdAt,
      expiryTime: expiryTime ?? this.expiryTime,
    );
  }
}
