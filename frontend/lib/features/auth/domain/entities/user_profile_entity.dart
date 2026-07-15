import 'package:equatable/equatable.dart';

/// User profile data attached to a [UserEntity].
///
/// Fields like [contributionScore], [parkingReportsCount], and [achievements]
/// are app-internal derived values and are not returned by the backend.
/// They default to safe empty values so the UI does not crash.
class UserProfileEntity extends Equatable {
  final String displayName;
  final String username;
  final String? avatarUrl;
  final String? biography;

  // ── App-internal fields (not from API — defaulted to zero/empty) ──────────
  final int contributionScore;
  final int parkingReportsCount;
  final List<String> achievements;

  const UserProfileEntity({
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.biography,
    this.contributionScore = 0,
    this.parkingReportsCount = 0,
    this.achievements = const [],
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
