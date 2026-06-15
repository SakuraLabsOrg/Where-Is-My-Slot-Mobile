import 'package:equatable/equatable.dart';

class Offer extends Equatable {
  final String id;
  final String title;
  final String description;
  final double discountPercentage;
  final DateTime startDate;
  final DateTime endDate;
  final String category;
  final String status; // 'Active', 'Draft', 'Expired', 'Archived'
  final List<String> images;
  final String? videoUrl;

  const Offer({
    required this.id,
    required this.title,
    required this.description,
    required this.discountPercentage,
    required this.startDate,
    required this.endDate,
    required this.category,
    required this.status,
    required this.images,
    this.videoUrl,
  });

  Offer copyWith({
    String? id,
    String? title,
    String? description,
    double? discountPercentage,
    DateTime? startDate,
    DateTime? endDate,
    String? category,
    String? status,
    List<String>? images,
    String? videoUrl,
  }) {
    return Offer(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      category: category ?? this.category,
      status: status ?? this.status,
      images: images ?? this.images,
      videoUrl: videoUrl ?? this.videoUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        discountPercentage,
        startDate,
        endDate,
        category,
        status,
        images,
        videoUrl,
      ];
}
