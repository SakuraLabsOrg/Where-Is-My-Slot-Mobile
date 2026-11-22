import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/domain/repositories/validation_repository.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class EmailScreen extends StatefulWidget {
  final String? redirect;

  const EmailScreen({super.key, this.redirect});

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final AuthBloc _authBloc;

  final Debouncer _emailDebouncer = Debouncer(delay: const Duration(milliseconds: 400));
  bool _isCheckingEmail = false;
  bool? _isEmailAvailable;
  bool _isCheckingExists = false;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
  }

  @override
  void dispose() {
    _emailDebouncer.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool get _isBusinessFlow =>
      widget.redirect != null &&
      (widget.redirect!.contains('onboarding') || widget.redirect!.contains('business'));

  void _onEmailChanged(String val) {
    final email = val.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      setState(() {
        _isCheckingEmail = false;
        _isEmailAvailable = null;
      });
      return;
    }

    setState(() {
      _isCheckingEmail = true;
    });

    _emailDebouncer.run(() async {
      final res = _isBusinessFlow
          ? await getIt<ValidationRepository>().checkBusinessEmailAvailability(email)
          : await getIt<ValidationRepository>().checkEmailAvailability(email);
      if (!mounted) return;
      setState(() {
        _isCheckingEmail = false;
        if (res.isSuccess) {
          _isEmailAvailable = res.dataOrThrow;
        } else {
          _isEmailAvailable = null;
        }
      });
    });
  }

  void _onContinue() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      setState(() {
        _isCheckingExists = true;
      });

      final existsResult = _isBusinessFlow
          ? await getIt<AuthRepository>().checkBusinessEmailExists(email)
          : await getIt<AuthRepository>().checkEmailExists(email);

      if (!mounted) return;
      setState(() {
        _isCheckingExists = false;
      });

      final redirectParam = widget.redirect != null ? '?redirect=${Uri.encodeComponent(widget.redirect!)}' : '';

      if (existsResult.isSuccess) {
        final exists = existsResult.dataOrThrow;
        if (exists) {
          AppSnackBar.show(
            context,
            message: 'This email is already registered. Please sign in.',
            type: SnackBarType.warning,
          );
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
    final isBusinessFlow = widget.redirect != null &&
        (widget.redirect!.contains('onboarding') || widget.redirect!.contains('business'));

    final redirectParam = widget.redirect != null ? '?redirect=${Uri.encodeComponent(widget.redirect!)}' : '';

    return BlocProvider.value(
      value: _authBloc,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: context.canPop()
              ? IconButton(
                  icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Colors.black87),
                  onPressed: () => context.pop(),
                )
              : null,
        ),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthOtpSent) {
              final redirect = widget.redirect != null ? '&redirect=${Uri.encodeComponent(widget.redirect!)}' : '';
              context.push('/auth/password?email=${Uri.encodeComponent(state.email)}$redirect');
            } else if (state is AuthFailure) {
              AppSnackBar.show(
                context,
                message: state.message,
                type: SnackBarType.error,
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading || _isCheckingExists;

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with Badge Icon
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.accentYellow.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              isBusinessFlow ? Icons.storefront_rounded : Icons.mark_email_read_rounded,
                              color: AppColors.accentYellow,
                              size: 28,
                            ),
                          ),
                          SizedBox(width: 3.5.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isBusinessFlow ? 'List Your Business' : 'Create Account',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isBusinessFlow
                                      ? 'Enter email to setup your business account'
                                      : 'Enter your email address to get started',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      // Card Container
                      Container(
                        padding: EdgeInsets.all(5.w),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.border,
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isBusinessFlow ? 'Business Email *' : 'Email Address *',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              enabled: !isLoading,
                              onChanged: _onEmailChanged,
                              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                              decoration: InputDecoration(
                                hintText: isBusinessFlow ? 'contact@business.com' : 'name@email.com',
                                hintStyle: TextStyle(
                                  color: isDark ? Colors.white38 : Colors.black38,
                                  fontSize: 13.5.sp,
                                ),
                                prefixIcon: Icon(
                                  Icons.email_outlined,
                                  color: isDark ? Colors.white60 : Colors.black54,
                                  size: 20,
                                ),
                                suffixIcon: _isCheckingEmail
                                    ? const UnconstrainedBox(
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        ),
                                      )
                                    : (_isEmailAvailable != null
                                        ? Icon(
                                            _isEmailAvailable! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                            color: _isEmailAvailable! ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                          )
                                        : null),
                                filled: true,
                                fillColor: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.border,
                                    width: 1.2,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.border,
                                    width: 1.2,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.accentYellow, width: 1.8),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email address';
                                }
                                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                if (!emailRegex.hasMatch(value.trim())) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            if (_isEmailAvailable == false) ...[
                              SizedBox(height: 1.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'This email is already registered.',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: const Color(0xFFEF4444),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      context.push('/auth/login$redirectParam', extra: _emailController.text.trim());
                                    },
                                    child: Text(
                                      'Sign In Here →',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.accentYellow,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 3.5.h),

                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 5.5.h,
                        child: ElevatedButton(
                          onPressed: (isLoading || _isEmailAvailable == false) ? null : _onContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentYellow,
                            foregroundColor: AppColors.primaryText,
                            disabledBackgroundColor: isDark ? const Color(0xFF33333E) : Colors.grey[300],
                            disabledForegroundColor: Colors.grey[500],
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryText),
                                  ),
                                )
                              : Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 3.h),

                      // Already have an account Option
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already registered? ',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                context.push('/auth/login$redirectParam');
                              },
                              child: Text(
                                'Sign In to Your Account',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accentYellow,
                                ),
                              ),
                            ),
                          ],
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
}
