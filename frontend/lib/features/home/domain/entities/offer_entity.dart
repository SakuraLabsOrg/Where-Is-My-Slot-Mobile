import 'package:equatable/equatable.dart';

class OfferEntity extends Equatable {
  final String id;
  final String businessName;
  final String title;
  final String description;
  final String imageUrl;

  const OfferEntity({
    required this.id,
    required this.businessName,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [id, businessName, title, description, imageUrl];
}
