import 'package:equatable/equatable.dart';

abstract class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

class CheckLocationPermissionStarted extends LocationEvent {}

class LocationSelectedManual extends LocationEvent {
  final String cityName;
  final double latitude;
  final double longitude;
  final String? address;

  const LocationSelectedManual({
    required this.cityName,
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [cityName, latitude, longitude, address];
}

class LocationChangeRequested extends LocationEvent {
  final String cityName;

  const LocationChangeRequested(this.cityName);

  @override
  List<Object?> get props => [cityName];
}
