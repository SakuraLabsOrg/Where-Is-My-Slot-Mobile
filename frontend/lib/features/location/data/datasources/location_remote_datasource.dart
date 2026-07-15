import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/network_result.dart';

/// Remote datasource for backend location search & user location update.
class LocationRemoteDataSource {
  final ApiClient _apiClient;

  LocationRemoteDataSource(this._apiClient);

  /// GET /location/search?query=... — no auth required.
  /// Uses the Nominatim geocoding API on the backend.
  Future<NetworkResult<Map<String, dynamic>>> searchLocation(String query) =>
      _apiClient.get<Map<String, dynamic>>(
        ApiConstants.locationSearch,
        queryParameters: {'query': query},
      );

  /// POST /location/set — requires Bearer token.
  Future<NetworkResult<Map<String, dynamic>>> setUserLocation({
    required String address,
    required double latitude,
    required double longitude,
  }) =>
      _apiClient.post<Map<String, dynamic>>(
        ApiConstants.locationSet,
        data: {
          'address': address,
          'latitude': latitude,
          'longitude': longitude,
        },
      );
}
