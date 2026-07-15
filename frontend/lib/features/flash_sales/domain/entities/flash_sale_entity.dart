import 'package:equatable/equatable.dart';

/// Mirrors the backend **FlashDeal** object exactly.
///
/// ```json
/// {
///   "id": "string",
///   "businessId": "string",
///   "offer": "string",
///   "image": "string",
///   "type": "string (default: 'DISCOUNT')",
///   "navigateLink": "string (optional)",
///   "activeUntil": "string (ISO Date, optional)",
///   "createdAt": "string (ISO Date)"
/// }
/// ```
class FlashDealEntity extends Equatable {
  final String id;
  final String businessId;
  final String offer;
  final String image;
  final String type; // 'DISCOUNT', 'OFFER', etc.
  final String? navigateLink;
  final DateTime? activeUntil;
  final DateTime createdAt;

  const FlashDealEntity({
    required this.id,
    required this.businessId,
    required this.offer,
    required this.image,
    this.type = 'DISCOUNT',
    this.navigateLink,
    this.activeUntil,
    required this.createdAt,
  });

  /// Whether the deal is still active.
  bool get isActive =>
      activeUntil == null || DateTime.now().isBefore(activeUntil!);

  /// Remaining time string for display (e.g. "2h 30m").
  String get timeRemaining {
    if (activeUntil == null) return '∞';
    final diff = activeUntil!.difference(DateTime.now());
    if (diff.isNegative) return 'Expired';
    if (diff.inHours >= 1) return '${diff.inHours}h';
    return '${diff.inMinutes}m';
  }

  @override
  List<Object?> get props => [
        id,
        businessId,
        offer,
        image,
        type,
        navigateLink,
        activeUntil,
        createdAt,
      ];

  FlashDealEntity copyWith({
    String? id,
    String? businessId,
    String? offer,
    String? image,
    String? type,
    String? navigateLink,
    DateTime? activeUntil,
    DateTime? createdAt,
  }) {
    return FlashDealEntity(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      offer: offer ?? this.offer,
      image: image ?? this.image,
      type: type ?? this.type,
      navigateLink: navigateLink ?? this.navigateLink,
      activeUntil: activeUntil ?? this.activeUntil,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// ---------------------------------------------------------------------------
// Legacy alias — keeps existing code that imports FlashSaleEntity compiling
// ---------------------------------------------------------------------------
typedef FlashSaleEntity = FlashDealEntity;
