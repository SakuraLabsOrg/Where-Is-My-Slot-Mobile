import 'dart:convert';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_result.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../business/data/datasources/business_remote_datasource.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';


/// Production [AuthRepository] implementation.
/// All data comes from the real backend via [AuthRemoteDataSource].
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl(this._remote, this._secureStorage);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Extracts the `data` map from a standard backend response:
  /// `{ "success": true, "data": { ... } }`
  Map<String, dynamic> _extractData(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) return data;
    return response; // fallback: data IS the response
  }

  // ---------------------------------------------------------------------------
  // Business Auth
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<bool>> checkBusinessEmailExists(String email) async {
    final result = await _remote.checkBusinessEmail(email);
    return result.when(
      success: (data) {
        final extracted = _extractData(data);
        final available = extracted['available'] as bool? ?? false;
        return Success(!available); // exists = !available
      },
      failure: (e) {
        if (e.message.toLowerCase().contains('already registered') ||
            e.statusCode == 400 ||
            e.statusCode == 409) {
          return const Success(true);
        }
        return Failure(e);
      },
    );
  }

  @override
  Future<NetworkResult<UserEntity>> businessRegister({
    required String email,
    required String password,
    required String otp,
  }) async {
    final verifyResult = await _remote.businessVerifyOtp(email: email, otp: otp);
    return verifyResult.whenAsync(
      success: (verifyData) async {
        final extracted = _extractData(verifyData);
        final verifiedToken = extracted['verifiedToken'] as String?;
        if (verifiedToken == null || verifiedToken.isEmpty) {
          return Failure(
            UnknownException(message: 'OTP verification failed: missing verified token'),
          );
        }
        final registerResult = await _remote.businessRegister(
          verifiedToken: verifiedToken,
          password: password,
        );
        return registerResult.whenAsync(
          success: (data) => _parseAuthResponse(data),
          failure: (e) async => Failure(e),
        );
      },
      failure: (e) async => Failure(e),
    );
  }

  @override
  Future<NetworkResult<UserEntity>> businessLogin({
    required String email,
    required String password,
  }) async {
    final result = await _remote.businessLogin(email: email, password: password);
    return result.whenAsync(
      success: (data) => _parseAuthResponse(data),
      failure: (e) async => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // Check email availability (used on login entry to determine new vs returning)
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<bool>> checkEmailExists(String email) async {
    final result = await _remote.checkAvailability(email: email);
    return result.when(
      success: (data) {
        final extracted = _extractData(data);
        // `available: true` means the email is NOT taken → user does NOT exist
        final available = extracted['available'] as bool? ?? true;
        return Success(!available); // emailExists = !available
      },
      failure: (e) => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // OTP
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<void>> sendOtp(String email) async {
    final result = await _remote.sendOtp(email);
    return result.when(
      success: (_) => const Success(null),
      failure: (e) => Failure(e),
    );
  }

  @override
  Future<NetworkResult<void>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final result = await _remote.verifyOtp(email: email, otp: otp);
    return result.when(
      success: (_) => const Success(null),
      failure: (e) => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // Register
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<UserEntity>> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required String otp,
  }) async {
    final result = await _remote.register(
      firstName: firstName,
      lastName: lastName,
      username: username,
      email: email,
      password: password,
      otp: otp,
    );
    return result.whenAsync(
      success: (data) => _parseAuthResponse(data),
      failure: (e) async => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // Check availability
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<bool>> checkAvailability({
    String? username,
    String? email,
  }) async {
    final result = await _remote.checkAvailability(
      username: username,
      email: email,
    );
    return result.when(
      success: (data) {
        final extracted = _extractData(data);
        return Success(extracted['available'] as bool? ?? false);
      },
      failure: (e) => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    final result = await _remote.login(email: email, password: password);
    return result.whenAsync(
      success: (data) => _parseAuthResponse(data),
      failure: (e) async => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // Set Password
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<void>> setPassword({
    required String newPassword,
    String? oldPassword,
  }) async {
    final result = await _remote.setPassword(
      newPassword: newPassword,
      oldPassword: oldPassword,
    );
    return result.when(
      success: (_) => const Success(null),
      failure: (e) => Failure(e),
    );
  }

  // ---------------------------------------------------------------------------
  // Get current user
  // ---------------------------------------------------------------------------

  @override
  Future<NetworkResult<UserEntity>> getMe() async {
    final loggedIn = await isLoggedIn();
    if (!loggedIn) {
      return Failure(UnauthorizedException(message: 'Not authenticated'));
    }

    final result = await _remote.getMe();
    return result.whenAsync(
      success: (data) async {
        try {
          // Backend /auth/me returns { "success": true, "data": null } for business
          // accounts not in the users table — fall back to GET /businesses/me.
          if (data['data'] == null &&
              !data.containsKey('user') &&
              !data.containsKey('business') &&
              !data.containsKey('id')) {
            final bizResult = await _fetchBusinessAsUser();
            if (bizResult != null) return bizResult;
            return Failure(UnknownException(message: 'User not found'));
          }
          final extracted = _extractData(data);
          final userJson =
              (extracted['user'] ?? extracted['business']) as Map<String, dynamic>? ?? extracted;
          if (userJson['id'] == null && userJson['email'] == null) {
            final bizResult = await _fetchBusinessAsUser();
            if (bizResult != null) return bizResult;
            return Failure(UnknownException(message: 'Invalid user payload'));
          }
          final user = UserModel.fromJson(userJson);
          return Success(user.toEntity());
        } catch (e) {
          return Failure(UnknownException(message: 'Failed to parse user: $e'));
        }
      },
      failure: (e) async {
        // Fallback: If /auth/me returns 404 or 403, try fetching business profile via GET /businesses/me
        if (e.statusCode == 404 || e.statusCode == 403) {
          final bizResult = await _fetchBusinessAsUser();
          if (bizResult != null) return bizResult;
        }
        return Failure(e);
      },
    );
  }

  /// Fetches the authenticated business profile via `GET /businesses/me` and
  /// maps it to a [UserEntity] with the `BUSINESS` role.
  Future<NetworkResult<UserEntity>?> _fetchBusinessAsUser() async {
    final bizResult = await getIt<BusinessRemoteDataSource>().getMyBusiness();
    if (bizResult is Success<Map<String, dynamic>>) {
      try {
        final bizExtracted = _extractData(bizResult.data);
        final bizJson = Map<String, dynamic>.from(
          (bizExtracted['business'] ?? bizExtracted) as Map<String, dynamic>,
        );
        if (!bizJson.containsKey('role') && !bizJson.containsKey('roles')) {
          bizJson['role'] = 'BUSINESS';
        }
        final user = UserModel.fromJson(bizJson);
        return Success(user.toEntity());
      } catch (_) {}
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Session management
  // ---------------------------------------------------------------------------

  @override
  Future<void> logout() async {
    await _secureStorage.clearAll();
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.getAccessToken();
    final flagged = await _secureStorage.isLoggedIn();
    if (token == null || token.isEmpty || !flagged) return false;

    if (_isJwtExpired(token)) {
      await _secureStorage.clearAll();
      return false;
    }
    return true;
  }

  /// Decodes the JWT payload and checks whether `exp` is in the past.
  bool _isJwtExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)))
          as Map<String, dynamic>;
      final exp = payload['exp'];
      if (exp is! num) return false;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      return DateTime.now().isAfter(expiry);
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Parses a login or register response, awaits storing the token, and returns a [UserEntity].
  /// Expected shape: `{ "success": true, "data": { "accessToken": "...", "user": {...} | "business": {...} } }`
  Future<NetworkResult<UserEntity>> _parseAuthResponse(Map<String, dynamic> data) async {
    try {
      final extracted = _extractData(data);
      final token = extracted['accessToken']?.toString();
      final userJson = (extracted['user'] ?? extracted['business']) as Map<String, dynamic>?;

      if (token == null || userJson == null) {
        return Failure(UnknownException(
          message: 'Invalid server response: missing accessToken or user/business details.',
        ));
      }

      final user = UserModel.fromJson(userJson);
      await _secureStorage.setAccessToken(token);
      await _secureStorage.setUserId(user.account.id);
      await _secureStorage.setLoggedIn(true);

      return Success(user.toEntity());
    } catch (e) {
      return Failure(
          UnknownException(message: 'Failed to parse auth response: $e'));
    }
  }

}

// ---------------------------------------------------------------------------
// NetworkResult.when & whenAsync extensions
// ---------------------------------------------------------------------------

extension _NetworkResultWhen<T> on NetworkResult<T> {
  R when<R>({
    required R Function(T data) success,
    required R Function(ApiException e) failure,
  }) {
    if (this is Success<T>) return success((this as Success<T>).data);
    return failure((this as Failure<T>).exception);
  }

  Future<R> whenAsync<R>({
    required Future<R> Function(T data) success,
    required Future<R> Function(ApiException e) failure,
  }) async {
    if (this is Success<T>) return await success((this as Success<T>).data);
    return await failure((this as Failure<T>).exception);
  }
}
