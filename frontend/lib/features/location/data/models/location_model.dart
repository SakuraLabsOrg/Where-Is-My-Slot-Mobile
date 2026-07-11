import '../../domain/entities/location_entity.dart';

class LocationModel extends LocationEntity {
  const LocationModel({
    required super.cityName,
    required super.latitude,
    required super.longitude,
    super.address,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      cityName: json['city_name'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      address: json['address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city_name': cityName,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  factory LocationModel.fromEntity(LocationEntity entity) {
    return LocationModel(
      cityName: entity.cityName,
      latitude: entity.latitude,
      longitude: entity.longitude,
      address: entity.address,
    );
  }

  LocationEntity toEntity() {
    return LocationEntity(
      cityName: cityName,
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }
}
