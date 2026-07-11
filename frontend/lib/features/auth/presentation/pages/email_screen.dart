import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class EmailScreen extends StatefulWidget {
  final String? redirect;

  const EmailScreen({
    super.key,
    this.redirect,
  });

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final AuthBloc _authBloc;
  bool _checkingEmail = false;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _authBloc.close();
    super.dispose();
  }

  void _onContinue() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      setState(() {
        _checkingEmail = true;
      });
      
      final existsResult = await getIt<AuthRepository>().checkEmailExists(email);
      
      if (!mounted) return;
      setState(() {
        _checkingEmail = false;
      });
      
      final redirectParam = widget.redirect != null ? '?redirect=${Uri.encodeComponent(widget.redirect!)}' : '';

      if (existsResult.isSuccess) {
        final exists = existsResult.dataOrThrow;
        if (exists) {
          context.push('/auth/login$redirectParam', extra: email);
        } else {
          _authBloc.add(AuthSendOtpRequested(email));
        }
      } else {
        AppSnackBar.show(
          context,
          message: existsResult.error?.message ?? 'Failed to check account. Please try again.',
          type: SnackBarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final redirectParam = widget.redirect != null ? '?redirect=${Uri.encodeComponent(widget.redirect!)}' : '';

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
            if (state is AuthOtpSent) {
              context.push('/auth/otp$redirectParam', extra: state.email);
            } else if (state is AuthFailure) {
              AppSnackBar.show(
                context,
                message: state.message,
                type: SnackBarType.error,
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading || _checkingEmail;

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
                        'Welcome to Slot',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Enter your email to get started. If you have an account, we will log you in, otherwise we will onboard you.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        'Email Address *',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !isLoading,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration('e.g. name@company.com', theme, isDark),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email address is required';
                          }
                          final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegExp.hasMatch(value.trim())) {
                            return 'Please enter a valid email address';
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
                            onPressed: isLoading ? null : _onContinue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.sp)),
                            ),
                            child: Text(
                              isLoading ? 'Sending...' : 'Continue',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            // Validate email first — login screen needs a valid email
                            final email = _emailController.text.trim();
                            final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (email.isEmpty || !emailRegExp.hasMatch(email)) {
                              AppSnackBar.show(
                                context,
                                message: 'Please enter a valid email address first.',
                                type: SnackBarType.warning,
                              );
                              return;
                            }
                            context.push('/auth/login$redirectParam', extra: email);
                          },
                          child: Text(
                            'Log in with Password instead',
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
      hintStyle: TextStyle(fontSize: 13.5.sp, color: isDark ? Colors.grey[600] : Colors.grey[400]),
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
