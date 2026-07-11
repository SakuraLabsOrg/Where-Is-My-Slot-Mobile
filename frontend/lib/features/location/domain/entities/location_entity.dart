import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final String cityName;
  final double latitude;
  final double longitude;
  final String? address;

  const LocationEntity({
    required this.cityName,
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [cityName, latitude, longitude, address];

  LocationEntity copyWith({
    String? cityName,
    double? latitude,
    double? longitude,
    String? address,
  }) {
    return LocationEntity(
      cityName: cityName ?? this.cityName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
    );
  }
}
