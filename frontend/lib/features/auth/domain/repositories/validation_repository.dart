import '../../../../core/network/network_result.dart';

abstract class ValidationRepository {
  Future<NetworkResult<bool>> checkEmailAvailability(String email);
  Future<NetworkResult<bool>> checkBusinessEmailAvailability(String email);
  Future<NetworkResult<bool>> checkUsernameAvailability(String username);
  bool isReservedUsername(String username);
  bool isValidUsernameFormat(String username);
}

