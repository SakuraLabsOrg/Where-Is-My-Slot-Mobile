import 'package:equatable/equatable.dart';

class BusinessMembership extends Equatable {
  final String businessId;
  final String businessName;
  final String role; // 'OWNER', 'MANAGER', 'STAFF', 'ANALYST'
  final List<String> permissions; // 'manage_offers', 'view_analytics', etc.

  const BusinessMembership({
    required this.businessId,
    required this.businessName,
    required this.role,
    required this.permissions,
  });

  @override
  List<Object?> get props => [
        businessId,
        businessName,
        role,
        permissions,
      ];
}
