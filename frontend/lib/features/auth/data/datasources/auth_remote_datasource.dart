import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/network_result.dart';

/// Thin network layer for user authentication.
/// Returns raw [Map<String, dynamic>] — mapping to domain entities
/// happens in the repository layer.
class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource(this._apiClient);

  // ---------------------------------------------------------------------------
  // OTP
  // ---------------------------------------------------------------------------

  /// POST /auth/send-otp
  Future<NetworkResult<Map<String, dynamic>>> sendOtp(String email) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.authSendOtp,
      data: {'email': email},
    );
  }

  /// POST /auth/verify-otp
  /// Returns `{ "success": bool, "data": { "message": "..." } }` for user flow
  Future<NetworkResult<Map<String, dynamic>>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.authVerifyOtp,
      data: {'email': email, 'otp': otp},
    );
  }

  // ---------------------------------------------------------------------------
  // Login / Register
  // ---------------------------------------------------------------------------

  /// POST /auth/login
  /// Returns `{ "success": bool, "data": { "accessToken": "...", "user": {...} } }`
  Future<NetworkResult<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.authLogin,
      data: {'email': email, 'password': password},
    );
  }

  /// POST /auth/register
  /// Requires a verified OTP in the payload (from a prior [verifyOtp] call).
  /// Returns the same structure as [login].
  Future<NetworkResult<Map<String, dynamic>>> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required String otp,
  }) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.authRegister,
      data: {
        'firstName': firstName,
        'lastName': lastName,
        'username': username,
        'email': email,
        'password': password,
        'otp': otp,
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Availability check
  // ---------------------------------------------------------------------------

  /// GET /auth/check-availability?username=...  OR  ?email=...
  Future<NetworkResult<Map<String, dynamic>>> checkAvailability({
    String? username,
    String? email,
  }) async {
    assert(username != null || email != null,
        'Provide at least one of username or email');
    return _apiClient.get<Map<String, dynamic>>(
      ApiConstants.authCheckAvailability,
      queryParameters: {
        'username': ?username,
        'email': ?email,
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Business Auth (/business-auth)
  // ---------------------------------------------------------------------------

  /// POST /business-auth/check-email
  Future<NetworkResult<Map<String, dynamic>>> checkBusinessEmail(String email) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.businessAuthCheckEmail,
      data: {'email': email},
    );
  }

  /// POST /business-auth/verify-otp
  /// Returns `{ "success": bool, "data": { "verified": bool, "verifiedToken": "..." } }`
  Future<NetworkResult<Map<String, dynamic>>> businessVerifyOtp({
    required String email,
    required String otp,
  }) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.businessAuthVerifyOtp,
      data: {'email': email, 'otp': otp},
    );
  }

  /// POST /business-auth/register
  Future<NetworkResult<Map<String, dynamic>>> businessRegister({
    required String verifiedToken,
    required String password,
  }) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.businessAuthRegister,
      data: {
        'verifiedToken': verifiedToken,
        'password': password,
      },
    );
  }

  /// POST /business-auth/login
  Future<NetworkResult<Map<String, dynamic>>> businessLogin({
    required String email,
    required String password,
  }) async {
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.businessAuthLogin,
      data: {'email': email, 'password': password},
    );
  }

  // ---------------------------------------------------------------------------
  // Authenticated endpoints
  // ---------------------------------------------------------------------------

  /// GET /auth/me  — requires Bearer token (injected by AuthInterceptor)
  Future<NetworkResult<Map<String, dynamic>>> getMe() async {
    return _apiClient.get<Map<String, dynamic>>(ApiConstants.authMe);
  }

  /// POST /auth/set-password  — requires Bearer token
  Future<NetworkResult<Map<String, dynamic>>> setPassword({
    required String newPassword,
    String? oldPassword,
  }) async {
    final body = <String, dynamic>{'newPassword': newPassword};
    if (oldPassword != null) body['oldPassword'] = oldPassword;
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.authSetPassword,
      data: body,
    );
  }
}


