import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String? redirect;
  
  // Registration parameters
  final String? password;
  final String? firstName;
  final String? lastName;
  final String? username;

  const OtpScreen({
    super.key,
    required this.email,
    this.redirect,
    this.password,
    this.firstName,
    this.lastName,
    this.username,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  late final AuthBloc _authBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  bool get _isBusinessFlow =>
      widget.redirect != null &&
      (widget.redirect!.contains('onboarding') || widget.redirect!.contains('business'));

  void _onVerify() {
    if (_formKey.currentState!.validate()) {
      final otp = _otpController.text.trim();
      if (_isBusinessFlow && widget.password != null) {
        // Register business directly via POST /business-auth/register
        _authBloc.add(AuthBusinessRegisterRequested(
          email: widget.email,
          password: widget.password!,
          otp: otp,
        ));
      } else if (widget.password != null &&
          widget.firstName != null &&
          widget.lastName != null &&
          widget.username != null) {
        // Register new user directly using all collected registration params
        _authBloc.add(AuthRegisterRequested(
          firstName: widget.firstName!,
          lastName: widget.lastName!,
          username: widget.username!,
          email: widget.email,
          password: widget.password!,
          otp: otp,
        ));
      } else {
        // Fallback or password reset verify OTP
        _authBloc.add(AuthVerifyOtpRequested(email: widget.email, otp: otp));
      }
    }
  }


  void _onResend() {
    _authBloc.add(AuthSendOtpRequested(widget.email));
    AppSnackBar.show(
      context,
      message: 'OTP code resent to ${widget.email}',
      type: SnackBarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _authBloc,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const AppBackButton(),
        ),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              // Sign up / login complete!
              if (widget.redirect != null && widget.redirect!.isNotEmpty) {
                context.go(widget.redirect!);
              } else if (state.user.account.roles.contains('BUSINESS')) {
                context.go('/business/dashboard');
              } else {
                context.go('/home');
              }
            } else if (state is AuthOtpVerified) {
              // Old reset-password verify otp success
              final redirectParam = widget.redirect != null
                  ? '?redirect=${Uri.encodeComponent(widget.redirect!)}'
                  : '';
              context.go('/auth/password$redirectParam');
            } else if (state is AuthFailure) {
              AppSnackBar.show(
                context,
                message: state.message,
                type: SnackBarType.error,
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 3.h),
                      Text(
                        'Verification Code',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'We have sent a 6-digit OTP code to ${widget.email}. Please enter it below.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        'OTP Code *',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        enabled: !isLoading,
                        style: TextStyle(fontSize: 17.sp, color: theme.colorScheme.onSurface, letterSpacing: 8),
                        decoration: _buildInputDecoration('######', theme, isDark),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Verification code is required';
                          }
                          if (value.trim().length < 6) {
                            return 'Please enter all 6 digits';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 5.h),
                      SizedBox(
                        width: double.infinity,
                        height: 6.h,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: theme.brightness == Brightness.light
                                ? const LinearGradient(
                                    colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  )
                                : null,
                            color: theme.brightness == Brightness.dark
                                ? theme.colorScheme.primary
                                : null,
                            borderRadius: BorderRadius.circular(14.sp),
                          ),
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _onVerify,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.sp)),
                            ),
                            child: Text(
                              isLoading ? 'Verifying...' : 'Verify Code',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Center(
                        child: TextButton(
                          onPressed: isLoading ? null : _onResend,
                          child: Text(
                            "Didn't receive code? Resend OTP",
                            style: TextStyle(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, ThemeData theme, bool isDark) {
    final defaultBorderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 14.sp, color: isDark ? Colors.grey[600] : Colors.grey[400]),
      filled: true,
      fillColor: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.sp),
        borderSide: BorderSide(color: defaultBorderColor, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.sp),
        borderSide: BorderSide(color: defaultBorderColor, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.sp),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2.0),
      ),
    );
  }
}
