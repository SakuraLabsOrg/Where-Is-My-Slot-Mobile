import 'package:equatable/equatable.dart';
import 'account_entity.dart';
import 'user_profile_entity.dart';
import 'business_membership.dart';

class UserEntity extends Equatable {
  final AccountEntity account;
  final UserProfileEntity profile;
  final List<BusinessMembership> memberships;

  const UserEntity({
    required this.account,
    required this.profile,
    required this.memberships,
  });

  @override
  List<Object?> get props => [
        account,
        profile,
        memberships,
      ];

  UserEntity copyWith({
    AccountEntity? account,
    UserProfileEntity? profile,
    List<BusinessMembership>? memberships,
  }) {
    return UserEntity(
      account: account ?? this.account,
      profile: profile ?? this.profile,
      memberships: memberships ?? this.memberships,
    );
  }
}
