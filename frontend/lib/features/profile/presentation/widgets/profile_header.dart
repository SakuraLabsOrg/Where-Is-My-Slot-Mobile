import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_images.dart';
import '../../../auth/domain/entities/user_profile_entity.dart';

class ProfileHeader extends StatelessWidget {
  final UserProfileEntity profile;
  final bool isDark;

  const ProfileHeader({
    super.key,
    required this.profile,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Cover Photo Banner
            Container(
              height: 18.h,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E1035), const Color(0xFF2E1B4E)]
                      : [const Color(0xFFE0E7FF), const Color(0xFFC7D2FE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Opacity(
                opacity: 0.1,
                child: CustomPaint(painter: GridPainter(isDark: isDark)),
              ),
            ),

            // Profile Picture with completion ring
            Positioned(
              bottom: -8.w,
              left: 5.w,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 22.w,
                    height: 22.w,
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(
                        value: _calculateCompletion(),
                        strokeWidth: 3.0,
                        backgroundColor: isDark ? const Color(0xFF2E2E2E) : const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _calculateCompletion() == 1.0 
                              ? Colors.green 
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  CircleAvatar(
                    radius: 9.w,
                    backgroundColor: theme.colorScheme.surface,
                    backgroundImage: CachedNetworkImageProvider(
                      profile.avatarUrl ?? AppImages.placeholderAvatar,
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: _calculateCompletion() == 1.0 ? Colors.green : theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(10.sp),
                        border: Border.all(
                          color: theme.scaffoldBackgroundColor,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '${(_calculateCompletion() * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // User Details
        Padding(
          padding: EdgeInsets.fromLTRB(5.w, 10.w, 5.w, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.displayName,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                '@${profile.username}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (profile.biography != null) ...[
                SizedBox(height: 1.5.h),
                Text(
                  profile.biography!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  double _calculateCompletion() {
    double score = 0.0;
    if (profile.displayName.trim().isNotEmpty) score += 0.25;
    if (profile.username.trim().isNotEmpty) score += 0.25;
    if (profile.avatarUrl != null && profile.avatarUrl!.trim().isNotEmpty) score += 0.25;
    if (profile.biography != null && profile.biography!.trim().isNotEmpty) score += 0.25;
    return score;
  }
}

class GridPainter extends CustomPainter {
  final bool isDark;
  GridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    const spacing = 20.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

