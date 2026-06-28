import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  final String displayName;
  final String username;
  final String? avatarUrl;
  final String? biography;
  final int contributionScore;
  final int parkingReportsCount;
  final List<String> achievements;

  const UserProfileEntity({
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.biography,
    required this.contributionScore,
    required this.parkingReportsCount,
    required this.achievements,
  });

  @override
  List<Object?> get props => [
        displayName,
        username,
        avatarUrl,
        biography,
        contributionScore,
        parkingReportsCount,
        achievements,
      ];

  UserProfileEntity copyWith({
    String? displayName,
    String? username,
    String? avatarUrl,
    String? biography,
    int? contributionScore,
    int? parkingReportsCount,
    List<String>? achievements,
  }) {
    return UserProfileEntity(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      biography: biography ?? this.biography,
      contributionScore: contributionScore ?? this.contributionScore,
      parkingReportsCount: parkingReportsCount ?? this.parkingReportsCount,
      achievements: achievements ?? this.achievements,
    );
  }
}
