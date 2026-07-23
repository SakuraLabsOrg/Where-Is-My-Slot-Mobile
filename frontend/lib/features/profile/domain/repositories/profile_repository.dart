import '../../../../core/network/network_result.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class ProfileRepository {
  Future<NetworkResult<UserEntity>> getProfile();
  Future<NetworkResult<UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? username,
    String? avatarUrl,
  });
}
