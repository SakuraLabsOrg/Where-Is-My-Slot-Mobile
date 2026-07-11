import '../../../../core/network/network_result.dart';
import '../entities/location_entity.dart';

abstract class LocationRepository {
  Future<NetworkResult<LocationEntity>> determineCurrentLocation();
  Future<void> saveCurrentCity(String city);
  Future<String?> getSavedCity();
}
