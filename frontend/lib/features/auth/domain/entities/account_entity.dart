import 'package:equatable/equatable.dart';

class AccountEntity extends Equatable {
  final String id;
  final String email;
  final String? phone;
  final List<String> roles;
  final String authProvider; // 'email', 'google', 'apple'
  final String status; // 'ACTIVE', 'SUSPENDED'
  final bool isVerified;
  final bool isPasswordSet;
  final DateTime createdAt;

  const AccountEntity({
    required this.id,
    required this.email,
    this.phone,
    required this.roles,
    required this.authProvider,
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
