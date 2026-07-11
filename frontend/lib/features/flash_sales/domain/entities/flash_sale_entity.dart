import 'package:equatable/equatable.dart';

class FlashSaleEntity extends Equatable {
  final String id;
  final String businessId;
  final String businessName;
  final String productName;
  final double discountPercentage;
  final double originalPrice;
  final double offerPrice;
  final int quantity;
  final int remainingStock;
  final DateTime startTime;
  final DateTime endTime;
  final String bannerUrl;
  final String status; // 'active', 'expired', 'scheduled'

  const FlashSaleEntity({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.productName,
    required this.discountPercentage,
    required this.originalPrice,
    required this.offerPrice,
    required this.quantity,
    required this.remainingStock,
    required this.startTime,
    required this.endTime,
    required this.bannerUrl,
    required this.status,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        businessName,
        productName,
        discountPercentage,
        originalPrice,
        offerPrice,
        quantity,
        remainingStock,
        startTime,
        endTime,
        bannerUrl,
        status,
      ];

  bool get isExpired => DateTime.now().isAfter(endTime);
  bool get isLive => DateTime.now().isAfter(startTime) && DateTime.now().isBefore(endTime) && remainingStock > 0;

  FlashSaleEntity copyWith({
    String? id,
    String? businessId,
    String? businessName,
    String? productName,
    double? discountPercentage,
    double? originalPrice,
    double? offerPrice,
    int? quantity,
    int? remainingStock,
    DateTime? startTime,
    DateTime? endTime,
    String? bannerUrl,
    String? status,
  }) {
    return FlashSaleEntity(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      businessName: businessName ?? this.businessName,
      productName: productName ?? this.productName,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      originalPrice: originalPrice ?? this.originalPrice,
      offerPrice: offerPrice ?? this.offerPrice,
      quantity: quantity ?? this.quantity,
      remainingStock: remainingStock ?? this.remainingStock,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      status: status ?? this.status,
    );
  }
}
