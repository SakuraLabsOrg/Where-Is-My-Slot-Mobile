import 'package:equatable/equatable.dart';

class MenuItemEntity extends Equatable {
  final String id;
  final String name;
  final double price;
  final String description;
  final String? imageUrl;
  final bool isAvailable;
  final Map<String, dynamic> attributes; // Dynamic parameters (e.g., duration, prescription, trainer)

  const MenuItemEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    this.imageUrl,
    required this.isAvailable,
    required this.attributes,
  });

  @override
  List<Object?> get props => [id, name, price, description, imageUrl, isAvailable, attributes];
}

class CategoryFieldSchema extends Equatable {
  final String key;
  final String label;
  final String fieldType; // 'text', 'number', 'boolean', 'dropdown'
  final bool isRequired;
  final List<String>? options; // For dropdown fields

  const CategoryFieldSchema({
    required this.key,
    required this.label,
    required this.fieldType,
    this.isRequired = false,
    this.options,
  });

  @override
  List<Object?> get props => [key, label, fieldType, isRequired, options];
}

class BusinessCategorySchema extends Equatable {
  final String categoryId;
  final String displayName;
  final String iconName;
  final List<CategoryFieldSchema> fields;

  const BusinessCategorySchema({
    required this.categoryId,
    required this.displayName,
    required this.iconName,
    required this.fields,
  });

  @override
  List<Object?> get props => [categoryId, displayName, iconName, fields];
}
