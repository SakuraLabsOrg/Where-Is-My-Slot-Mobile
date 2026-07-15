import '../../domain/entities/flash_sale_entity.dart';

/// Parses the backend **FlashDeal** object.
class FlashDealModel extends FlashDealEntity {
  const FlashDealModel({
    required super.id,
    required super.businessId,
    required super.offer,
    required super.image,
    super.type,
    super.navigateLink,
    super.activeUntil,
    required super.createdAt,
  });

  factory FlashDealModel.fromJson(Map<String, dynamic> json) {
    return FlashDealModel(
      id: json['id']?.toString() ?? '',
      businessId: json['businessId']?.toString() ?? '',
      offer: json['offer']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      type: json['type']?.toString() ?? 'DISCOUNT',
      navigateLink: json['navigateLink']?.toString(),
      activeUntil: json['activeUntil'] != null
          ? DateTime.tryParse(json['activeUntil'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'businessId': businessId,
        'offer': offer,
        'image': image,
        'type': type,
        'navigateLink': navigateLink,
        'activeUntil': activeUntil?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };
}

// Legacy alias
typedef FlashSaleModel = FlashDealModel;
