import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/network_result.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource(this._apiClient);

  Future<NetworkResult<void>> sendOtp(String email) async {
    return await _apiClient.post<void>(
      ApiConstants.sendOtp,
      data: {'email': email},
    );
  }

  Future<NetworkResult<Map<String, dynamic>>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    return await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.verifyOtp,
      data: {'email': email, 'otp': otp},
    );
  }

  Future<NetworkResult<void>> setPassword({
    required String newPassword,
    String? oldPassword,
  }) async {
    return await _apiClient.post<void>(
      ApiConstants.setPassword,
      data: {
        'newPassword': newPassword,
        'oldPassword': oldPassword,
      }..removeWhere((key, value) => value == null),
    );
  }

  Future<NetworkResult<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    return await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
  }

  Future<NetworkResult<Map<String, dynamic>>> getMe() async {
    return await _apiClient.get<Map<String, dynamic>>(ApiConstants.me);
  }
}
