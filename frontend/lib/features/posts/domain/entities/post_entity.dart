import 'package:equatable/equatable.dart';

enum PostType { normal, offer, announcement, event, product, service }

/// Mirrors the backend **Post** object exactly.
///
/// ```json
/// {
///   "id": "string",
///   "text": "string",
///   "image": "string (optional)",
///   "tags": ["string"],
///   "location": "string (optional)",
///   "views": "number",
///   "businessId": "string",
///   "createdAt": "string (ISO Date)",
///   "updatedAt": "string (ISO Date)"
/// }
/// ```
class PostEntity extends Equatable {
  final String id;
  final String businessId;
  final String text;
  final String? image;
  final List<String> tags;
  final String? location;
  final int views;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String businessName;
  final String? businessLogo;
  final bool businessVerified;
  final bool isLiked;
  final int likesCount;

  const PostEntity({
    required this.id,
    required this.businessId,
    required this.text,
    this.image,
    this.tags = const [],
    this.location,
    this.views = 0,
    required this.createdAt,
    required this.updatedAt,
    this.businessName = '',
    this.businessLogo,
    this.businessVerified = false,
    this.isLiked = false,
    this.likesCount = 0,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        text,
        image,
        tags,
        location,
        views,
        createdAt,
        updatedAt,
        businessName,
        businessLogo,
        businessVerified,
        isLiked,
        likesCount,
      ];

  PostEntity copyWith({
    String? id,
    String? businessId,
    String? text,
    String? image,
    List<String>? tags,
    String? location,
    int? views,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? businessName,
    String? businessLogo,
    bool? businessVerified,
    bool? isLiked,
    int? likesCount,
  }) {
    return PostEntity(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      text: text ?? this.text,
      image: image ?? this.image,
      tags: tags ?? this.tags,
      location: location ?? this.location,
      views: views ?? this.views,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      businessName: businessName ?? this.businessName,
      businessLogo: businessLogo ?? this.businessLogo,
      businessVerified: businessVerified ?? this.businessVerified,
      isLiked: isLiked ?? this.isLiked,
      likesCount: likesCount ?? this.likesCount,
    );
  }
}
