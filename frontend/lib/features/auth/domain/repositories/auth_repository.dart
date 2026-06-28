import '../../../../core/network/network_result.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<NetworkResult<bool>> checkEmailExists(String email);
  Future<NetworkResult<void>> sendOtp(String email);

  Future<NetworkResult<UserEntity>> verifyOtp({
    required String email,
    required String otp,
  });

  Future<NetworkResult<void>> setPassword({
    required String newPassword,
    String? oldPassword,
  });

  Future<NetworkResult<UserEntity>> login({
    required String email,
    required String password,
  });

  Future<NetworkResult<UserEntity>> getMe();

  Future<void> logout();

  Future<bool> isLoggedIn();
}
