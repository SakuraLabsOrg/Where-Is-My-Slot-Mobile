import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_event.dart';
import '../widgets/profile_header.dart';
import '../widgets/contributions_view.dart';
import '../widgets/business_hub.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger an auth check on every mount so the screen is always fresh.
    // The global AuthBloc singleton will emit the current auth state.
    context.read<AuthBloc>().add(AuthCheckStatusRequested());
    _loadBusinesses();
  }

  void _loadBusinesses() {
    context.read<BusinessBloc>().add(BusinessLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // User just logged in (or session confirmed) — load their businesses
          _loadBusinesses();
        }
        if (state is AuthUnauthenticated) {
          // Clear business state on logout
          context.read<BusinessBloc>().add(BusinessClearRequested());
        }
      },
      builder: (context, state) {
        // ── Loading ──────────────────────────────────────────────────────────
        if (state is AuthLoading || state is AuthInitial) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: SafeArea(
              child: SkeletonLoader.buildGuestProfileSkeleton(context),
            ),
          );
        }

        // ── Guest / Not signed-in ─────────────────────────────────────────
        if (state is! AuthAuthenticated) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: 4.w),
                  child: GestureDetector(
                    onTap: () => context.push('/account-settings'),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF242424) : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.settings_outlined,
                        size: 18,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(child: _buildGuestView(theme, isDark)),
          );
        }

        // ── Authenticated ────────────────────────────────────────────────────
        final UserEntity user = state.user;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 4.w),
                child: GestureDetector(
                  onTap: () => context.push('/account-settings'),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.0),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.settings_outlined,
                      size: 20,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeader(
                  profile: user.profile,
                  isDark: isDark,
                ),
                BusinessHub(isDark: isDark),
                if (!user.account.roles.contains('BUSINESS'))
                  ContributionsView(profile: user.profile, isDark: isDark),
                SizedBox(height: 4.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGuestView(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(5.w, 4.h, 5.w, 2.h),
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF242424), const Color(0xFF1A1A1A)]
                  : [const Color(0xFFF8FAFC), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24.sp),
            border: Border.all(
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.account_circle_outlined,
                  color: const Color(0xFFFACC15),
                  size: 24.sp,
                ),
              ),
              SizedBox(height: 2.5.h),
              Text(
                'Sign In to Your Account',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 18.sp,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 1.5.h),
              Text(
                'Sign in to save offers, follow your favourite businesses, and get notified of flash deals nearby.',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 3.5.h),
              SizedBox(
                width: double.infinity,
                height: 5.5.h,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(14.sp),
                  ),
                  child: ElevatedButton(
                    onPressed: () => context.push('/auth'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.sp),
                      ),
                    ),
                    child: Text(
                      'Sign In / Create Account',
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
      ],
    );
  }
}
