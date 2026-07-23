import '../../../../core/network/network_result.dart';
import '../entities/location_entity.dart';

class LocationSearchResult {
  final String displayName;
  final double latitude;
  final double longitude;
  final String? country;
  final String? state;
  final String? city;
  final String? address;
  final String? pincode;

  const LocationSearchResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.country,
    this.state,
    this.city,
    this.address,
    this.pincode,
  });
}

abstract class LocationRepository {
  Future<NetworkResult<List<String>>> getCountries();
  Future<NetworkResult<List<String>>> getStates(String country);
  Future<NetworkResult<List<String>>> getCities(String country, String state);
  Future<NetworkResult<List<LocationSearchResult>>> searchLocations(String query);
  Future<NetworkResult<LocationSearchResult>> reverseGeocode(double lat, double lon);
  Future<String?> getSavedCity();
  Future<void> saveCurrentCity(String cityName);
  Future<NetworkResult<LocationEntity>> determineCurrentLocation();
}
