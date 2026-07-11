import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

class WelcomeAuthScreen extends StatelessWidget {
  final String? redirect;

  const WelcomeAuthScreen({
    super.key,
    this.redirect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final redirectParam = redirect != null ? '?redirect=${Uri.encodeComponent(redirect!)}' : '';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const AppBackButton(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.local_offer_rounded,
                  color: const Color(0xFFFACC15),
                  size: 32.sp,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'Welcome to Slot',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppColors.primaryText,
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                'Discover nearby deals, view real-time crowdsourced parking, and follow your favorite merchants.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.5.sp,
                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 5.8.h,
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
                    onPressed: () => context.push('/auth/email$redirectParam'),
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
                      'Continue with Email',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              if (Platform.isAndroid) ...[
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  height: 5.8.h,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/auth/email$redirectParam'),
                    icon: Image.network(
                      'https://www.google.com/favicon.ico',
                      height: 2.2.h,
                      width: 2.2.h,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 2.2.h,
                        width: 2.2.h,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: const Text('G', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    label: Text(
                      'Continue with Google',
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,
                      foregroundColor: theme.colorScheme.onSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.sp),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              if (Platform.isIOS) ...[
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  height: 5.8.h,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/auth/email$redirectParam'),
                    icon: Icon(
                      Icons.apple,
                      color: isDark ? Colors.white : Colors.black,
                      size: 20.sp,
                    ),
                    label: Text(
                      'Continue with Apple',
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,
                      foregroundColor: theme.colorScheme.onSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.sp),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              SizedBox(height: 2.5.h),

              // Existing User Direct Action
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  GestureDetector(
                    // Route through email screen — it checks if the account exists
                    // and correctly routes to login (existing) or OTP (new).
                    // Jumping to /auth/login directly leaves email empty.
                    onTap: () => context.push('/auth/email$redirectParam'),
                    child: Text(
                      'Log In',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              TextButton(
                onPressed: () => context.go('/home'),
                child: Text(
                  'Explore as Guest',
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),

              SizedBox(height: 1.5.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  'By continuing, you agree to our Terms of Service and Privacy Policy.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11.5.sp,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
