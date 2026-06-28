import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_result.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/business_membership.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SecureStorageService _secureStorage;
  String? _tempEmail;

  AuthRepositoryImpl(this._secureStorage);

  @override
  Future<NetworkResult<bool>> checkEmailExists(String email) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final emailLower = email.toLowerCase();
    final isNew = emailLower.contains('new') || 
                  emailLower.contains('setup') || 
                  emailLower.contains('register') || 
                  emailLower.contains('guest');
    return Success(!isNew);
  }

  @override
  Future<NetworkResult<void>> sendOtp(String email) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _tempEmail = email;
    return const Success(null);
  }

  @override
  Future<NetworkResult<UserEntity>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));

    final isNew = email.toLowerCase().contains('new') || email.toLowerCase().contains('setup');

    final account = AccountEntity(
      id: 'mock-user-id-123',
      email: email,
      phone: '1234567890',
      roles: const ['USER'],
      authProvider: 'email',
      status: 'ACTIVE',
      isVerified: true,
      isPasswordSet: !isNew,
      createdAt: DateTime.now(),
    );

    final profile = UserProfileEntity(
      displayName: isNew ? 'Guest Explorer' : 'Jane Doe',
      username: isNew ? 'new_guest' : 'janedoe',
      avatarUrl: 'https://placehold.co/150x150/7C3AED/FFFFFF/png?text=User',
      biography: 'Love discovering street flash sales and updating parking capacities!',
      contributionScore: isNew ? 0 : 120,
      parkingReportsCount: isNew ? 0 : 4,
      achievements: isNew ? const [] : const ['First Report', 'Slot Finder'],
    );

    final memberships = isNew
        ? const <BusinessMembership>[]
        : const [
            BusinessMembership(
              businessId: 'mock-biz-coffee-id',
              businessName: 'Slot Coffee House',
              role: 'OWNER',
              permissions: ['manage_offers', 'view_analytics', 'report_parking'],
            ),
          ];

    final user = UserEntity(
      account: account,
      profile: profile,
      memberships: memberships,
    );

    await _secureStorage.setAccessToken('mock-jwt-token-xyz');
    await _secureStorage.setUserId(account.id);
    await _secureStorage.setLoggedIn(true);

    return Success(user);
  }

  @override
  Future<NetworkResult<void>> setPassword({
    required String newPassword,
    String? oldPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    return const Success(null);
  }

  @override
  Future<NetworkResult<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));

    if (password.length < 4) {
      return Failure(ApiException(
        message: 'Invalid credentials. Password must be at least 4 characters.',
        statusCode: 401,
      ));
    }

    final account = AccountEntity(
      id: 'mock-user-id-123',
      email: email,
      phone: '1234567890',
      roles: const ['USER'],
      authProvider: 'email',
      status: 'ACTIVE',
      isVerified: true,
      isPasswordSet: true,
      createdAt: DateTime.now(),
    );

    final profile = const UserProfileEntity(
      displayName: 'Jane Doe',
      username: 'janedoe',
      avatarUrl: 'https://placehold.co/150x150/7C3AED/FFFFFF/png?text=User',
      biography: 'Love discovering street flash sales and updating parking capacities!',
      contributionScore: 120,
      parkingReportsCount: 4,
      achievements: ['First Report', 'Slot Finder'],
    );

    final memberships = const [
      BusinessMembership(
        businessId: 'mock-biz-coffee-id',
        businessName: 'Slot Coffee House',
        role: 'OWNER',
        permissions: ['manage_offers', 'view_analytics', 'report_parking'],
      ),
    ];

    final user = UserEntity(
      account: account,
      profile: profile,
      memberships: memberships,
    );

    await _secureStorage.setAccessToken('mock-jwt-token-xyz');
    await _secureStorage.setUserId(account.id);
    await _secureStorage.setLoggedIn(true);

    return Success(user);
  }

  @override
  Future<NetworkResult<UserEntity>> getMe() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final loggedIn = await isLoggedIn();
    if (!loggedIn) {
      return Failure(UnauthorizedException(message: 'Not authenticated'));
    }

    final email = _tempEmail ?? 'janedoe@business.com';
    final isNew = email.toLowerCase().contains('new') || email.toLowerCase().contains('setup');

    final account = AccountEntity(
      id: 'mock-user-id-123',
      email: email,
      phone: '1234567890',
      roles: const ['USER'],
      authProvider: 'email',
      status: 'ACTIVE',
      isVerified: true,
      isPasswordSet: true,
      createdAt: DateTime.now(),
    );

    final profile = UserProfileEntity(
      displayName: isNew ? 'Guest Explorer' : 'Jane Doe',
      username: isNew ? 'new_guest' : 'janedoe',
      avatarUrl: 'https://placehold.co/150x150/7C3AED/FFFFFF/png?text=User',
      biography: 'Love discovering street flash sales and updating parking capacities!',
      contributionScore: isNew ? 0 : 120,
      parkingReportsCount: isNew ? 0 : 4,
      achievements: isNew ? const [] : const ['First Report', 'Slot Finder'],
    );

    final memberships = isNew
        ? const <BusinessMembership>[]
        : const [
            BusinessMembership(
              businessId: 'mock-biz-coffee-id',
              businessName: 'Slot Coffee House',
              role: 'OWNER',
              permissions: ['manage_offers', 'view_analytics', 'report_parking'],
            ),
          ];

    return Success(UserEntity(
      account: account,
      profile: profile,
      memberships: memberships,
    ));
  }

  @override
  Future<void> logout() async {
    await _secureStorage.clearAll();
  }

  @override
  Future<bool> isLoggedIn() async {
    final hasToken = await _secureStorage.getAccessToken() != null;
    final loggedInFlag = await _secureStorage.isLoggedIn();
    return hasToken && loggedInFlag;
  }
}
