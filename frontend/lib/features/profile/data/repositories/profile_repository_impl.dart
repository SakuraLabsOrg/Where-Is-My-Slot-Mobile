import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_result.dart';
import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final AuthRemoteDataSource _remote;

  ProfileRepositoryImpl(this._remote);

  @override
  Future<NetworkResult<UserEntity>> getProfile() async {
    final result = await _remote.getMe();
    return result.when(
      success: (data) {
        final extracted = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        final userJson = extracted['user'] as Map<String, dynamic>? ?? extracted;
        final user = UserModel.fromJson(userJson);
        return Success(user.toEntity());
      },
      failure: (e) => Failure(e),
    );
  }

  @override
  Future<NetworkResult<UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? username,
    String? avatarUrl,
  }) async {
    final result = await _remote.getMe();
    return result.when(
      success: (data) {
        final extracted = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        final userJson = extracted['user'] as Map<String, dynamic>? ?? extracted;
        final user = UserModel.fromJson(userJson);
        return Success(user.toEntity());
      },
      failure: (e) => Failure(e),
    );
  }
}

extension _NetworkResultWhen<T> on NetworkResult<T> {
  R when<R>({
    required R Function(T data) success,
    required R Function(ApiException e) failure,
  }) {
    if (this is Success<T>) return success((this as Success<T>).data);
    return failure((this as Failure<T>).exception);
  }
}
