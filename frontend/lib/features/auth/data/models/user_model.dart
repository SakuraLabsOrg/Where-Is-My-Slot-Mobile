import '../../domain/entities/account_entity.dart';
import '../../domain/entities/business_membership.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/user_profile_entity.dart';

/// Parses the flat user object returned by the backend on login/register/me.
///
/// **Flat API response (login / register / /auth/me):**
/// ```json
/// {
///   "id": "string",
///   "email": "string",
///   "role": "USER | BUSINESS | SUPER_ADMIN",
///   "isPasswordSet": "boolean",
///   "isVerified": "boolean",
///   "status": "ACTIVE | SUSPENDED",
///   "name": "string (optional)",
///   "username": "string (optional)",
///   "avatarUrl": "string (optional)",
///   "phone": "string (optional)",
///   "createdAt": "string (ISO Date)",
///   "updatedAt": "string (ISO Date)"
/// }
/// ```
class UserModel extends UserEntity {
  const UserModel({
    required super.account,
    required super.profile,
    super.memberships = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // ── Account ──────────────────────────────────────────────────────────────
    // Role(s) — API returns a single "role" string or a "roles" list
    final List<String> roles;
    if (json['roles'] is List) {
      roles = (json['roles'] as List).map((e) => e.toString()).toList();
    } else if (json['role'] != null) {
      roles = [json['role'].toString()];
    } else {
      roles = ['USER'];
    }

    final account = AccountEntity(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      roles: roles,
      authProvider: json['authProvider']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      isVerified: json['isVerified'] as bool? ?? false,
      isPasswordSet: json['isPasswordSet'] as bool? ?? false,
      createdAt: _parseDate(json['createdAt']),
    );

    // ── Profile ───────────────────────────────────────────────────────────────
    // Build displayName from name OR firstName+lastName
    final combinedName =
        '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim();
    final displayName = json['name']?.toString() ??
        (combinedName.isNotEmpty ? combinedName : 'User');

    final profile = UserProfileEntity(
      displayName: displayName,
      username: json['username']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString(),
      biography: json['biography']?.toString(),
      // These fields don't come from the API — defaults are fine
      contributionScore: json['contributionScore'] as int? ?? 0,
      parkingReportsCount: json['parkingReportsCount'] as int? ?? 0,
      achievements: json['achievements'] is List
          ? (json['achievements'] as List).map((e) => e.toString()).toList()
          : const [],
    );

    // ── Memberships (app-internal, not from API) ───────────────────────────
    final memberships = json['memberships'] is List
        ? (json['memberships'] as List).map((e) {
            final map = e as Map<String, dynamic>;
            return BusinessMembership(
              businessId: map['businessId']?.toString() ?? '',
              businessName: map['businessName']?.toString() ?? '',
              role: map['role']?.toString() ?? 'OWNER',
              permissions: map['permissions'] is List
                  ? (map['permissions'] as List)
                      .map((p) => p.toString())
                      .toList()
                  : const [],
            );
          }).toList()
        : <BusinessMembership>[];

    return UserModel(
      account: account,
      profile: profile,
      memberships: memberships,
    );
  }

  static DateTime _parseDate(dynamic value) =>
      value != null ? DateTime.tryParse(value.toString()) ?? DateTime.now() : DateTime.now();

  UserEntity toEntity() => this;
}
