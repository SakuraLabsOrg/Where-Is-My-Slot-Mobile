import '../../../../core/network/network_result.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Check if email already has an account (uses /auth/check-availability).
  Future<NetworkResult<bool>> checkEmailExists(String email);

  /// Send OTP to [email] — POST /auth/send-otp
  Future<NetworkResult<void>> sendOtp(String email);

  /// Verify OTP — POST /auth/verify-otp.
  /// For the user flow this returns a message only (no user/token).
  /// The otp is re-submitted in the [register] call.
  Future<NetworkResult<void>> verifyOtp({
    required String email,
    required String otp,
  });

  /// Register a new user — POST /auth/register.
  /// Requires a valid [otp] from a prior [verifyOtp] call.
  Future<NetworkResult<UserEntity>> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required String otp,
  });

  /// Check if username or email is available — GET /auth/check-availability
  Future<NetworkResult<bool>> checkAvailability({
    String? username,
    String? email,
  });

  /// Check if email already has a business account (uses /business-auth/check-email).
  Future<NetworkResult<bool>> checkBusinessEmailExists(String email);

  /// Register a new business — POST /business-auth/register
  Future<NetworkResult<UserEntity>> businessRegister({
    required String email,
    required String password,
    required String otp,
  });

  /// Business login — POST /business-auth/login
  Future<NetworkResult<UserEntity>> businessLogin({
    required String email,
    required String password,
  });

  /// Login with email + password — POST /auth/login
  Future<NetworkResult<UserEntity>> login({
    required String email,
    required String password,
  });


  /// Change / set password — POST /auth/set-password
  Future<NetworkResult<void>> setPassword({
    required String newPassword,
    String? oldPassword,
  });

  /// Fetch current authenticated user — GET /auth/me
  Future<NetworkResult<UserEntity>> getMe();

  /// Clear local session (no backend call)
  Future<void> logout();

  /// Returns true if a valid access token is stored locally
  Future<bool> isLoggedIn();
}

