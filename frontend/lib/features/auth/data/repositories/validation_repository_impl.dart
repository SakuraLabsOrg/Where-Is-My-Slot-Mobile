import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_result.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../domain/repositories/validation_repository.dart';

class ValidationRepositoryImpl implements ValidationRepository {
  final AuthRemoteDataSource _remote;

  static const List<String> _reservedUsernames = [
    'admin',
    'administrator',
    'support',
    'help',
    'root',
    'slot',
    'official',
    'system',
    'business',
    'user',
  ];

  ValidationRepositoryImpl(this._remote);

  @override
  Future<NetworkResult<bool>> checkEmailAvailability(String email) async {
    final result = await _remote.checkAvailability(email: email);
    return result.when(
      success: (data) {
        final extracted = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;

        bool isAvailable = false;
        if (extracted.containsKey('emailAvailable')) {
          isAvailable = (extracted['emailAvailable'] as bool?) ?? false;
        } else if (extracted.containsKey('available')) {
          isAvailable = (extracted['available'] as bool?) ?? false;
        } else if (extracted.containsKey('exists')) {
          isAvailable = !(extracted['exists'] as bool? ?? true);
        } else if (extracted.containsKey('isAvailable')) {
          isAvailable = (extracted['isAvailable'] as bool?) ?? false;
        }
        return Success(isAvailable);
      },
      failure: (e) => Failure(e),
    );
  }

  @override
  Future<NetworkResult<bool>> checkBusinessEmailAvailability(String email) async {
    final result = await _remote.checkBusinessEmail(email);
    return result.when(
      success: (data) {
        final extracted = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;

        final isAvailable = (extracted['available'] as bool?) ?? false;
        return Success(isAvailable);
      },
      failure: (e) {
        if (e.message.toLowerCase().contains('already registered') ||
            e.statusCode == 400 ||
            e.statusCode == 409) {
          return const Success(false);
        }
        return Failure(e);
      },
    );
  }


  @override
  Future<NetworkResult<bool>> checkUsernameAvailability(String username) async {
    if (isReservedUsername(username) || !isValidUsernameFormat(username)) {
      return const Success(false);
    }
    final result = await _remote.checkAvailability(username: username);
    return result.when(
      success: (data) {
        final extracted = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;

        bool isAvailable = false;
        if (extracted.containsKey('usernameAvailable')) {
          isAvailable = (extracted['usernameAvailable'] as bool?) ?? false;
        } else if (extracted.containsKey('available')) {
          isAvailable = (extracted['available'] as bool?) ?? false;
        } else if (extracted.containsKey('exists')) {
          isAvailable = !(extracted['exists'] as bool? ?? true);
        } else if (extracted.containsKey('isAvailable')) {
          isAvailable = (extracted['isAvailable'] as bool?) ?? false;
        }
        return Success(isAvailable);
      },
      failure: (e) => Failure(e),
    );
  }

  @override
  bool isReservedUsername(String username) {
    return _reservedUsernames.contains(username.trim().toLowerCase());
  }

  @override
  bool isValidUsernameFormat(String username) {
    final regex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
    return regex.hasMatch(username.trim());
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
