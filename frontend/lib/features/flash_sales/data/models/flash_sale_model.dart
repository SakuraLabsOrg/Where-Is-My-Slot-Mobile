import '../../domain/entities/flash_sale_entity.dart';

class FlashSaleModel extends FlashSaleEntity {
  const FlashSaleModel({
    required super.id,
    required super.businessId,
    required super.businessName,
    required super.productName,
    required super.discountPercentage,
    required super.originalPrice,
    required super.offerPrice,
    required super.quantity,
    required super.remainingStock,
    required super.startTime,
    required super.endTime,
    required super.bannerUrl,
    required super.status,
  });

  factory FlashSaleModel.fromJson(Map<String, dynamic> json) {
    return FlashSaleModel(
      id: json['id'] as String? ?? '',
      businessId: json['business_id'] as String? ?? '',
      businessName: json['business_name'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['original_price'] as num?)?.toDouble() ?? 0.0,
      offerPrice: (json['offer_price'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] as int? ?? 0,
      remainingStock: json['remaining_stock'] as int? ?? 0,
      startTime: DateTime.parse(json['start_time'] as String? ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['end_time'] as String? ?? DateTime.now().toIso8601String()),
      bannerUrl: json['banner_url'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'business_name': businessName,
      'product_name': productName,
      'discount_percentage': discountPercentage,
      'original_price': originalPrice,
      'offer_price': offerPrice,
      'quantity': quantity,
      'remaining_stock': remainingStock,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'banner_url': bannerUrl,
      'status': status,
    };
  }

  factory FlashSaleModel.fromEntity(FlashSaleEntity entity) {
    return FlashSaleModel(
      id: entity.id,
      businessId: entity.businessId,
      businessName: entity.businessName,
      productName: entity.productName,
      discountPercentage: entity.discountPercentage,
      originalPrice: entity.originalPrice,
      offerPrice: entity.offerPrice,
      quantity: entity.quantity,
      remainingStock: entity.remainingStock,
      startTime: entity.startTime,
      endTime: entity.endTime,
      bannerUrl: entity.bannerUrl,
      status: entity.status,
    );
  }
}
