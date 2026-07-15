import 'dart:convert';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_result.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../onboarding/data/repositories/business_repository.dart';
import '../../domain/repositories/business_repository.dart';
import '../datasources/business_remote_datasource.dart';

/// Production [BusinessRepository] backed by the real API.
class BusinessRepositoryImpl implements BusinessRepository {
  final BusinessRemoteDataSource _remote;

  BusinessRepositoryImpl(this._remote);

  Map<String, dynamic> _extractData(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) return data;
    return response;
  }

  @override
  Future<NetworkResult<List<ListedBusiness>>> fetchMyBusinesses() async {
    final result = await _remote.getMyBusiness();
    return result.when(
      success: (data) async {
        final extracted = _extractData(data);
        // Clear pending business cache since we have active business profile
        await getIt<SecureStorageService>().setPendingBusinessJson(null);
        try {
          final biz = ListedBusiness.fromJson(extracted);
          return Success([biz]);
        } catch (e) {
          return Failure(UnknownException(message: 'Parse error: $e'));
        }
      },
      failure: (e) async {
        // If 403 Forbidden, check if we have a pending business cached!
        if (e.statusCode == 403) {
          final secureStorage = getIt<SecureStorageService>();
          final pendingJson = await secureStorage.getPendingBusinessJson();
          if (pendingJson != null) {
            try {
              final bizMap = jsonDecode(pendingJson) as Map<String, dynamic>;
              final biz = ListedBusiness.fromJson(bizMap);
              return Success([biz]);
            } catch (_) {}
          }
          // Synthesize placeholder pending business if the user's role is already BUSINESS
          try {
            final authMeResult = await getIt<AuthRepository>().getMe();
            if (authMeResult.isSuccess) {
              final user = authMeResult.dataOrThrow;
              if (user.account.roles.contains('BUSINESS')) {
                final syntheticBiz = ListedBusiness(
                  name: "${user.profile.displayName}'s Business",
                  email: user.account.email,
                  phone: user.account.phone ?? '',
                  category: "Local Business",
                  description: "Awaiting admin approval...",
                  address: "",
                  city: "",
                  state: "",
                  pincode: "",
                  parkingAvailable: false,
                  amenities: const [],
                  images: const [],
                  status: 'PENDING',
                );
                return Success([syntheticBiz]);
              }
            }
          } catch (_) {}
        }
        return Failure(e);
      },
    );
  }

  @override
  Future<NetworkResult<ListedBusiness>> onboardBusiness(
      ListedBusiness business, String password) async {
    final payload = business.toJson();
    payload['password'] = password;
    final result = await _remote.onboardBusiness(payload);
    return result.when(
      success: (data) async {
        try {
          final extracted = _extractData(data);
          // onboard response: { business: {...}, accessToken: "..." }
          final bizJson = extracted['business'] as Map<String, dynamic>? ?? extracted;
          final biz = ListedBusiness.fromJson(bizJson);
          if (biz.status == 'PENDING') {
            await getIt<SecureStorageService>().setPendingBusinessJson(jsonEncode(bizJson));
          }
          return Success(biz);
        } catch (e) {
          return Failure(UnknownException(message: 'Parse error: $e'));
        }
      },
      failure: (e) => Failure(e),
    );
  }

  @override
  Future<NetworkResult<ListedBusiness>> updateMyBusiness(
      ListedBusiness business) async {
    final result = await _remote.updateMyBusiness(business.toJson());
    return result.when(
      success: (data) {
        try {
          final extracted = _extractData(data);
          return Success(ListedBusiness.fromJson(extracted));
        } catch (e) {
          return Failure(UnknownException(message: 'Parse error: $e'));
        }
      },
      failure: (e) => Failure(e),
    );
  }
}

// ---------------------------------------------------------------------------
// NetworkResult.when extension — local convenience
// ---------------------------------------------------------------------------

extension _NetworkResultWhen<T> on NetworkResult<T> {
  R when<R>({
    required R Function(T data) success,
    required R Function(ApiException e) failure,
  }) {
    if (this is Success<T>) return success((this as Success<T>).data);
    return failure((this as Failure<T>).exception);
  }
}
