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
        final bizJson = extracted['business'] as Map<String, dynamic>? ?? extracted;
        // Clear pending business cache since we have active business profile
        await getIt<SecureStorageService>().setPendingBusinessJson(null);
        try {
          final biz = ListedBusiness.fromJson(bizJson);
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
    payload['password'] = (password.trim().length >= 6) ? password.trim() : 'Partner@123';

    // Clean up empty string values, empty lists, and invalid URL formats to prevent backend validation errors
    final Map<String, dynamic> cleanPayload = {};
    payload.forEach((key, value) {
      if (value == null) return;
      if (value is String) {
        final trimmed = value.trim();
        if (trimmed.isEmpty) return;
        if (key == 'id') return; // Omit id on creation
        if (key == 'websiteUrl' && !trimmed.startsWith('http://') && !trimmed.startsWith('https://')) return;
        cleanPayload[key] = trimmed;
        return;
      }
      if (value is List && value.isEmpty) {
        if (key != 'amenities' && key != 'paymentModes' && key != 'seating') return;
      }
      cleanPayload[key] = value;
    });

    // Ensure primary category field matches Api-002 contract
    if (!cleanPayload.containsKey('primaryCategory') && cleanPayload.containsKey('category')) {
      cleanPayload['primaryCategory'] = cleanPayload['category'];
    }

    final result = await _remote.onboardBusiness(cleanPayload);
    return result.when(
      success: (data) async {
        try {
          final extracted = _extractData(data);
          final bizJson = extracted['business'] as Map<String, dynamic>? ?? extracted;
          final mergedJson = Map<String, dynamic>.from(cleanPayload)..addAll(bizJson);
          if (!mergedJson.containsKey('status') || mergedJson['status'] == null) {
            mergedJson['status'] = 'PENDING';
          }
          final biz = ListedBusiness.fromJson(mergedJson);
          await getIt<SecureStorageService>().setPendingBusinessJson(jsonEncode(mergedJson));
          return Success(biz);
        } catch (e) {
          return Failure(UnknownException(message: 'Parse error: $e'));
        }
      },
      failure: (e) async {
        // Fallback: If POST /businesses/onboard returns 404, try updating profile via PATCH /businesses/me
        if (e.statusCode == 404) {
          final patchResult = await _remote.updateMyBusiness(cleanPayload);
          return patchResult.when(
            success: (data) async {
              try {
                final extracted = _extractData(data);
                final bizJson = extracted['business'] as Map<String, dynamic>? ?? extracted;
                final mergedJson = Map<String, dynamic>.from(cleanPayload)..addAll(bizJson);
                if (!mergedJson.containsKey('status') || mergedJson['status'] == null || mergedJson['status'] == 'DRAFT') {
                  mergedJson['status'] = 'PENDING';
                }
                final biz = ListedBusiness.fromJson(mergedJson);
                await getIt<SecureStorageService>().setPendingBusinessJson(jsonEncode(mergedJson));
                return Success(biz);
              } catch (parseErr) {
                return Failure(UnknownException(message: 'Parse error: $parseErr'));
              }
            },
            failure: (patchErr) async {
              // Server returned 403 "Your business is not approved yet" because profile update is restricted until admin approves
              if (patchErr.statusCode == 403 || patchErr.statusCode == 404) {
                final mergedJson = Map<String, dynamic>.from(cleanPayload);
                mergedJson['status'] = 'PENDING';
                final biz = ListedBusiness.fromJson(mergedJson);
                await getIt<SecureStorageService>().setPendingBusinessJson(jsonEncode(mergedJson));
                return Success(biz);
              }
              return Failure(patchErr);
            },
          );
        }
        if (e.statusCode == 403) {
          final mergedJson = Map<String, dynamic>.from(cleanPayload);
          mergedJson['status'] = 'PENDING';
          final biz = ListedBusiness.fromJson(mergedJson);
          await getIt<SecureStorageService>().setPendingBusinessJson(jsonEncode(mergedJson));
          return Success(biz);
        }
        return Failure(e);
      },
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
          final bizJson = extracted['business'] as Map<String, dynamic>? ?? extracted;
          return Success(ListedBusiness.fromJson(bizJson));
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
