import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/debouncer.dart';
import '../../domain/repositories/validation_repository.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class BasicProfileScreen extends StatefulWidget {
  final String? redirect;
  final String? email;
  final String? password;

  const BasicProfileScreen({
    super.key,
    this.redirect,
    this.email,
    this.password,
  });

  @override
  State<BasicProfileScreen> createState() => _BasicProfileScreenState();
}

class _BasicProfileScreenState extends State<BasicProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _picker = ImagePicker();
  
  XFile? _profileImage;
  late final AuthBloc _authBloc;

  final Debouncer _usernameDebouncer = Debouncer(delay: const Duration(milliseconds: 400));
  bool _isCheckingUsername = false;
  bool? _isUsernameAvailable;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isBusinessFlow = widget.redirect != null &&
          (widget.redirect!.contains('business') || widget.redirect!.contains('onboarding'));
      if (isBusinessFlow && widget.email != null && widget.password != null) {
        final cleanEmail = widget.email!.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '');
        final redirect = '&redirect=${Uri.encodeComponent(widget.redirect!)}';
        final emailEnc = Uri.encodeComponent(widget.email!);
        final passEnc = Uri.encodeComponent(widget.password!);
        final firstEnc = Uri.encodeComponent('Business');
        final lastEnc = Uri.encodeComponent('Partner');
        final userEnc = Uri.encodeComponent(cleanEmail.isEmpty ? 'biz_partner' : cleanEmail);
        context.go('/auth/otp?email=$emailEnc&password=$passEnc&firstName=$firstEnc&lastName=$lastEnc&username=$userEnc$redirect');
      }
    });
  }

  @override
  void dispose() {
    _usernameDebouncer.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String val) {
    final username = val.trim();
    final validationRepo = getIt<ValidationRepository>();

    if (username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = null;
      });
      return;
    }

    if (validationRepo.isReservedUsername(username) ||
        !validationRepo.isValidUsernameFormat(username)) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
      });
      return;
    }

    setState(() {
      _isCheckingUsername = true;
    });

    _usernameDebouncer.run(() async {
      final res = await validationRepo.checkUsernameAvailability(username);
      if (!mounted) return;
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = res.isSuccess ? res.dataOrThrow : null;
      });
    });
  }

  Future<void> _pickImage() async {
    try {
      final selected = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (selected != null) {
        setState(() {
          _profileImage = selected;
        });
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Error selecting image: $e',
          type: SnackBarType.error,
        );
      }
    }
  }

  void _onComplete() {
    if (_formKey.currentState!.validate()) {
      if (widget.email != null && widget.password != null) {
        // Registration flow: route to OTP screen to enter code and complete signup
        final redirect = widget.redirect != null
            ? '&redirect=${Uri.encodeComponent(widget.redirect!)}'
            : '';
        final emailEnc = Uri.encodeComponent(widget.email!);
        final passEnc = Uri.encodeComponent(widget.password!);
        final firstEnc = Uri.encodeComponent(_firstNameController.text.trim());
        final lastEnc = Uri.encodeComponent(_lastNameController.text.trim());
        final userEnc = Uri.encodeComponent(_usernameController.text.trim());
        context.go(
            '/auth/otp?email=$emailEnc&password=$passEnc&firstName=$firstEnc&lastName=$lastEnc&username=$userEnc$redirect');
      } else {
        // Fallback for mock flow / updates if no params present
        final redirectParam = widget.redirect != null ? '?redirect=${Uri.encodeComponent(widget.redirect!)}' : '';
        context.go('/auth/account-type$redirectParam');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _authBloc,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              // Not used in registration routing anymore, as the OtpScreen is final.
              // Kept for updates fallback.
              if (state is AuthAuthenticated) {
                AppSnackBar.show(
                  context,
                  message: 'Profile setup complete! Welcome to Slot.',
                  type: SnackBarType.success,
                );
                final redirectParam = widget.redirect != null ? '?redirect=${Uri.encodeComponent(widget.redirect!)}' : '';
                context.go('/auth/account-type$redirectParam');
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

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 3.h),
                      Text(
                        'Complete Your Profile',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Set up your public profile to interact with the parking community and check merchant slots.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 4.h),

                      Center(
                        child: GestureDetector(
                          onTap: isLoading ? null : _pickImage,
                          behavior: HitTestBehavior.opaque,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 12.w,
                                backgroundColor: isDark ? const Color(0xFF242424) : Colors.grey[200],
                                backgroundImage: _profileImage != null
                                    ? FileImage(File(_profileImage!.path))
                                    : null,
                                child: _profileImage == null
                                    ? Icon(
                                        Icons.person,
                                        size: 32.sp,
                                        color: isDark ? Colors.grey[700] : Colors.grey[400],
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFACC15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 14,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),

                      // Side-by-side First Name & Last Name
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'First Name *',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : AppColors.primaryText,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                TextFormField(
                                  controller: _firstNameController,
                                  enabled: !isLoading,
                                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                                  decoration: _buildInputDecoration('Jane', theme, isDark),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Last Name *',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : AppColors.primaryText,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                TextFormField(
                                  controller: _lastNameController,
                                  enabled: !isLoading,
                                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                                  decoration: _buildInputDecoration('Doe', theme, isDark),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      Text(
                        'Username *',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _usernameController,
                        enabled: !isLoading,
                        onChanged: _onUsernameChanged,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration(
                          'e.g. janedoe123',
                          theme,
                          isDark,
                          suffixIcon: _isCheckingUsername
                              ? const UnconstrainedBox(
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : (_isUsernameAvailable != null
                                  ? Icon(
                                      _isUsernameAvailable!
                                          ? Icons.check_circle_rounded
                                          : Icons.cancel_rounded,
                                      color: _isUsernameAvailable!
                                          ? const Color(0xFF22C55E)
                                          : const Color(0xFFEF4444),
                                    )
                                  : null),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Username is required';
                          }
                          final trimmed = value.trim();
                          if (trimmed.length < 3) {
                            return 'Username must be at least 3 characters';
                          }
                          if (!getIt<ValidationRepository>().isValidUsernameFormat(trimmed)) {
                            return 'Use 3-20 letters, numbers, or underscores';
                          }
                          if (getIt<ValidationRepository>().isReservedUsername(trimmed)) {
                            return 'This username is reserved';
                          }
                          if (_isUsernameAvailable == false) {
                            return 'This username is already taken';
                          }
                          return null;
                        },
                      ),
                      if (_isUsernameAvailable == false) ...[
                        SizedBox(height: 0.8.h),
                        Text(
                          'This username is already taken or invalid.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ] else if (_isUsernameAvailable == true) ...[
                        SizedBox(height: 0.8.h),
                        Text(
                          'Username is available!',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF22C55E),
                          ),
                        ),
                      ],
                      SizedBox(height: 5.h),

                      SizedBox(
                        width: double.infinity,
                        height: 6.h,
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
                            onPressed: isLoading ? null : _onComplete,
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
                              isLoading ? 'Completing...' : 'Complete Setup',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    String hint,
    ThemeData theme,
    bool isDark, {
    Widget? suffixIcon,
  }) {
    final defaultBorderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13.5.sp, color: isDark ? Colors.grey[600] : Colors.grey[400]),
      suffixIcon: suffixIcon,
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
