import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_result.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final Dio _dio;

  final Map<String, List<String>> _statesCache = {};
  final Map<String, List<String>> _citiesCache = {};
  List<String>? _countriesCache;

  LocationRepositoryImpl(this._dio);

  @override
  Future<String?> getSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('saved_user_city');
  }

  @override
  Future<void> saveCurrentCity(String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_user_city', cityName);
  }

  @override
  Future<NetworkResult<LocationEntity>> determineCurrentLocation() async {
    return const Success(LocationEntity(
      cityName: 'Bengaluru',
      latitude: 12.9716,
      longitude: 77.5946,
    ));
  }

  @override
  Future<NetworkResult<List<String>>> getCountries() async {
    if (_countriesCache != null && _countriesCache!.isNotEmpty) {
      return Success(_countriesCache!);
    }
    try {
      final response = await _dio.get(ApiConstants.countriesNowIso);
      final data = response.data['data'] as List<dynamic>? ?? [];
      final countries = data
          .map((e) => (e['name'] ?? '').toString())
          .where((e) => e.isNotEmpty)
          .toList()
        ..sort();
      _countriesCache = countries;
      return Success(countries);
    } catch (e) {
      return Failure(UnknownException(message: 'Failed to load countries: $e'));
    }
  }

  @override
  Future<NetworkResult<List<String>>> getStates(String country) async {
    final cacheKey = country.trim().toLowerCase();
    if (_statesCache.containsKey(cacheKey)) {
      return Success(_statesCache[cacheKey]!);
    }
    try {
      final response = await _dio.post(
        ApiConstants.countriesNowStates,
        data: {'country': country},
      );
      final statesData = response.data['data']?['states'] as List<dynamic>? ?? [];
      final states = statesData
          .map((e) => (e['name'] ?? '').toString())
          .where((e) => e.isNotEmpty)
          .toList()
        ..sort();
      _statesCache[cacheKey] = states;
      return Success(states);
    } catch (e) {
      return Failure(UnknownException(message: 'Failed to load states: $e'));
    }
  }

  @override
  Future<NetworkResult<List<String>>> getCities(String country, String state) async {
    final cacheKey = '${country}_$state'.toLowerCase();
    if (_citiesCache.containsKey(cacheKey)) {
      return Success(_citiesCache[cacheKey]!);
    }
    try {
      final response = await _dio.post(
        ApiConstants.countriesNowCities,
        data: {'country': country, 'state': state},
      );
      final citiesData = response.data['data'] as List<dynamic>? ?? [];
      final cities = citiesData
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList()
        ..sort();
      _citiesCache[cacheKey] = cities;
      return Success(cities);
    } catch (e) {
      return Failure(UnknownException(message: 'Failed to load cities: $e'));
    }
  }

  @override
  Future<NetworkResult<List<LocationSearchResult>>> searchLocations(String query) async {
    if (query.trim().isEmpty) return const Success([]);
    try {
      final response = await _dio.get(
        ApiConstants.nominatimSearch,
        queryParameters: {
          'q': query,
          'format': 'json',
          'addressdetails': 1,
          'limit': 5,
        },
        options: Options(headers: {'User-Agent': 'WhereIsMySlotFlutterApp/1.0'}),
      );
      final list = response.data as List<dynamic>? ?? [];
      final results = list.map((item) {
        final address = item['address'] as Map<String, dynamic>? ?? {};
        final lat = double.tryParse((item['lat'] ?? '0').toString()) ?? 0.0;
        final lon = double.tryParse((item['lon'] ?? '0').toString()) ?? 0.0;
        return LocationSearchResult(
          displayName: (item['display_name'] ?? '').toString(),
          latitude: lat,
          longitude: lon,
          country: (address['country'] ?? '').toString(),
          state: (address['state'] ?? address['region'] ?? '').toString(),
          city: (address['city'] ?? address['town'] ?? address['village'] ?? '').toString(),
          address: (address['road'] ?? address['suburb'] ?? address['neighbourhood'] ?? '').toString(),
          pincode: (address['postcode'] ?? '').toString(),
        );
      }).toList();
      return Success(results);
    } catch (e) {
      return Failure(UnknownException(message: 'Search location failed: $e'));
    }
  }

  @override
  Future<NetworkResult<LocationSearchResult>> reverseGeocode(double lat, double lon) async {
    try {
      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'format': 'json',
          'addressdetails': 1,
        },
        options: Options(headers: {'User-Agent': 'WhereIsMySlotFlutterApp/1.0'}),
      );
      final item = response.data as Map<String, dynamic>? ?? {};
      final address = item['address'] as Map<String, dynamic>? ?? {};
      final result = LocationSearchResult(
        displayName: (item['display_name'] ?? '').toString(),
        latitude: lat,
        longitude: lon,
        country: (address['country'] ?? '').toString(),
        state: (address['state'] ?? address['region'] ?? '').toString(),
        city: (address['city'] ?? address['town'] ?? address['village'] ?? '').toString(),
        address: (address['road'] ?? address['suburb'] ?? address['neighbourhood'] ?? '').toString(),
        pincode: (address['postcode'] ?? '').toString(),
      );
      return Success(result);
    } catch (e) {
      return Failure(UnknownException(message: 'Reverse geocode failed: $e'));
    }
  }
}
