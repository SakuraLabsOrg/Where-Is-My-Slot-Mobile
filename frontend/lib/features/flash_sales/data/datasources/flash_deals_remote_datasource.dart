import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/network_result.dart';

/// Remote datasource for Flash Deals API.
class FlashDealsRemoteDataSource {
  final ApiClient _apiClient;

  FlashDealsRemoteDataSource(this._apiClient);

  /// GET /flash-deals — no auth required
  Future<NetworkResult<Map<String, dynamic>>> getFlashDeals() =>
      _apiClient.get<Map<String, dynamic>>(ApiConstants.flashDeals);

  /// POST /flash-deals — requires BUSINESS Bearer token
  Future<NetworkResult<Map<String, dynamic>>> createFlashDeal({
    required String offer,
    required String image,
    String type = 'DISCOUNT',
    String? navigateLink,
    DateTime? activeUntil,
  }) =>
      _apiClient.post<Map<String, dynamic>>(
        ApiConstants.flashDeals,
        data: {
          'offer': offer,
          'image': image,
          'type': type,
          if (navigateLink != null) 'navigateLink': navigateLink,
          if (activeUntil != null) 'activeUntil': activeUntil.toIso8601String(),
        },
      );
}
