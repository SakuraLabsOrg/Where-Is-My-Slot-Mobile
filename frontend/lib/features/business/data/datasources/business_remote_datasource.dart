import 'dart:io';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/network_result.dart';

/// Remote datasource for all business-related API calls.
class BusinessRemoteDataSource {
  final ApiClient _apiClient;

  BusinessRemoteDataSource(this._apiClient);

  // ---------------------------------------------------------------------------
  // Explore (public)
  // ---------------------------------------------------------------------------

  /// GET /businesses/explore — no auth required
  Future<NetworkResult<Map<String, dynamic>>> exploreBusinesses() {
    return _apiClient.get<Map<String, dynamic>>(ApiConstants.businessesExplore);
  }

  // ---------------------------------------------------------------------------
  // My Business (authenticated BUSINESS role)
  // ---------------------------------------------------------------------------

  /// GET /businesses/me
  Future<NetworkResult<Map<String, dynamic>>> getMyBusiness() {
    return _apiClient.get<Map<String, dynamic>>(ApiConstants.businessesMe);
  }

  /// PATCH /businesses/me
  Future<NetworkResult<Map<String, dynamic>>> updateMyBusiness(
      Map<String, dynamic> data) {
    return _apiClient.patch<Map<String, dynamic>>(
      ApiConstants.businessesMe,
      data: data,
    );
  }

  /// POST /businesses/onboard — requires verifiedToken as Bearer
  Future<NetworkResult<Map<String, dynamic>>> onboardBusiness(
      Map<String, dynamic> data) {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.businessesOnboard,
      data: data,
    );
  }

  // ---------------------------------------------------------------------------
  // Image upload (multipart/form-data)
  // ---------------------------------------------------------------------------

  /// POST /businesses/upload-image
  Future<NetworkResult<Map<String, dynamic>>> uploadImage(File file) {
    return _apiClient.uploadMultipart<Map<String, dynamic>>(
      ApiConstants.businessesUploadImage,
      file: file,
      fieldName: 'file',
    );
  }
}
