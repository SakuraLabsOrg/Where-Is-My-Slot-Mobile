import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/network_result.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationService _locationService;
  static const String _keyCityCache = 'cached_city_name';

  LocationRepositoryImpl(this._locationService);

  @override
  Future<NetworkResult<LocationEntity>> determineCurrentLocation() async {
    try {
      final isPermitted = await _locationService.checkPermission();
      if (!isPermitted) {
        return Failure(ApiException(
          message: 'Location permission denied.',
          statusCode: 401,
        ));
      }

      final position = await _locationService.getCurrentCoordinates();
      if (position == null) {
        return Failure(ApiException(
          message: 'Unable to acquire GPS coordinates.',
          statusCode: 404,
        ));
      }

      final city = await _locationService.reverseGeocodeCity(
        position.latitude,
        position.longitude,
      );

      final cityName = city ?? 'Bengaluru'; // Default fallback city if geocoding fails

      final entity = LocationEntity(
        cityName: cityName,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await saveCurrentCity(cityName);
      return Success(entity);
    } catch (e) {
      return Failure(ApiException(
        message: 'Location error: ${e.toString()}',
        statusCode: 500,
      ));
    }
  }

  @override
  Future<void> saveCurrentCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCityCache, city);
  }

  @override
  Future<String?> getSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCityCache);
  }
}
