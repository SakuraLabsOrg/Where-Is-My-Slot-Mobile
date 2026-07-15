import 'package:equatable/equatable.dart';

/// Core account data returned by the backend authentication APIs.
class AccountEntity extends Equatable {
  final String id;
  final String email;
  final String? phone;
  final List<String> roles;
  final String? authProvider; // 'email', 'google', 'apple' — nullable in flat response
  final String status; // 'ACTIVE', 'SUSPENDED'
  final bool isVerified;
  final bool isPasswordSet;
  final DateTime createdAt;

  const AccountEntity({
    required this.id,
    required this.email,
    this.phone,
    required this.roles,
    this.authProvider,
    required this.status,
    required this.isVerified,
    required this.isPasswordSet,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        phone,
        roles,
        authProvider,
        status,
        isVerified,
        isPasswordSet,
        createdAt,
      ];
}
