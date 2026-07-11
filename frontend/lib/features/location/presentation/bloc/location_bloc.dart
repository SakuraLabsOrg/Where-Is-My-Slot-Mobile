import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/entities/location_entity.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository _locationRepository;

  LocationBloc(this._locationRepository) : super(LocationInitial()) {
    on<CheckLocationPermissionStarted>(_onCheckLocationPermissionStarted);
    on<LocationSelectedManual>(_onLocationSelectedManual);
    on<LocationChangeRequested>(_onLocationChangeRequested);
  }

  Future<void> _onCheckLocationPermissionStarted(
    CheckLocationPermissionStarted event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoading());
    
    // Check if we already have a cached city
    final savedCity = await _locationRepository.getSavedCity();
    if (savedCity != null && savedCity.isNotEmpty) {
      emit(LocationLoadSuccess(LocationEntity(
        cityName: savedCity,
        latitude: 12.9716, // Default city center coordinates
        longitude: 77.5946,
      )));
      return;
    }

    final result = await _locationRepository.determineCurrentLocation();
    if (result.isSuccess) {
      emit(LocationLoadSuccess(result.dataOrThrow));
    } else {
      emit(LocationPermissionDenied());
    }
  }

  Future<void> _onLocationSelectedManual(
    LocationSelectedManual event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoading());
    await _locationRepository.saveCurrentCity(event.cityName);
    emit(LocationLoadSuccess(LocationEntity(
      cityName: event.cityName,
      latitude: event.latitude,
      longitude: event.longitude,
      address: event.address,
    )));
  }

  Future<void> _onLocationChangeRequested(
    LocationChangeRequested event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoading());
    await _locationRepository.saveCurrentCity(event.cityName);
    emit(LocationLoadSuccess(LocationEntity(
      cityName: event.cityName,
      latitude: 12.9716,
      longitude: 77.5946,
    )));
  }
}
