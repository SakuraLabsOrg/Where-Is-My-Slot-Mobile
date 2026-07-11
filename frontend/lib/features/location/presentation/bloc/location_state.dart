import 'package:equatable/equatable.dart';
import '../../domain/entities/location_entity.dart';

abstract class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationPermissionDenied extends LocationState {}

class LocationLoadSuccess extends LocationState {
  final LocationEntity location;

  const LocationLoadSuccess(this.location);

  @override
  List<Object?> get props => [location];
}

class LocationLoadFailure extends LocationState {
  final String errorMessage;

  const LocationLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
