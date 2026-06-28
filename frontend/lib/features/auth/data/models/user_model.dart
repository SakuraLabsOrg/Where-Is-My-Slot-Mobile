import '../../domain/entities/user_entity.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/business_membership.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.account,
    required super.profile,
    required super.memberships,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final accountJson = json['account'] as Map<String, dynamic>? ?? json;
    final profileJson = json['profile'] as Map<String, dynamic>? ?? json;

    final List<String> parsedRoles = (accountJson['roles'] as List?)?.map((e) => e.toString()).toList() ?? ['USER'];

    final account = AccountEntity(
      id: accountJson['id'] as String? ?? json['id'] as String? ?? 'mock-id',
      email: accountJson['email'] as String? ?? json['email'] as String? ?? '',
      phone: accountJson['phone'] as String?,
      roles: parsedRoles,
      authProvider: accountJson['authProvider'] as String? ?? 'email',
      status: accountJson['status'] as String? ?? 'ACTIVE',
      isVerified: accountJson['isVerified'] as bool? ?? true,
      isPasswordSet: accountJson['isPasswordSet'] as bool? ?? json['isPasswordSet'] as bool? ?? false,
      createdAt: accountJson['createdAt'] != null
          ? DateTime.parse(accountJson['createdAt'] as String)
          : DateTime.now(),
    );

    final profile = UserProfileEntity(
      displayName: profileJson['name'] as String? ?? json['name'] as String? ?? 'Guest User',
      username: profileJson['username'] as String? ?? json['username'] as String? ?? 'guest',
      avatarUrl: profileJson['avatarUrl'] as String?,
      biography: profileJson['biography'] as String?,
      contributionScore: profileJson['contributionScore'] as int? ?? 0,
      parkingReportsCount: profileJson['parkingReportsCount'] as int? ?? 0,
      achievements: (profileJson['achievements'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );

    final membershipsList = (json['memberships'] as List?)?.map((e) {
      final map = e as Map<String, dynamic>;
      return BusinessMembership(
        businessId: map['businessId'] as String,
        businessName: map['businessName'] as String,
        role: map['role'] as String? ?? 'OWNER',
        permissions: (map['permissions'] as List?)?.map((p) => p.toString()).toList() ?? [],
      );
    }).toList() ?? [];

    return UserModel(
      account: account,
      profile: profile,
      memberships: membershipsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account': {
        'id': account.id,
        'email': account.email,
        'phone': account.phone,
        'roles': account.roles,
        'authProvider': account.authProvider,
        'status': account.status,
        'isVerified': account.isVerified,
        'isPasswordSet': account.isPasswordSet,
        'createdAt': account.createdAt.toIso8601String(),
      },
      'profile': {
        'name': profile.displayName,
        'username': profile.username,
        'avatarUrl': profile.avatarUrl,
        'biography': profile.biography,
        'contributionScore': profile.contributionScore,
        'parkingReportsCount': profile.parkingReportsCount,
        'achievements': profile.achievements,
      },
      'memberships': memberships.map((e) => {
        'businessId': e.businessId,
        'businessName': e.businessName,
        'role': e.role,
        'permissions': e.permissions,
      }).toList(),
    };
  }

  UserEntity toEntity() => this;
}
