import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../widgets/business_stepper.dart';
import '../bloc/onboarding_state_controller.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

class OnboardingBasicsScreen extends StatefulWidget {
  const OnboardingBasicsScreen({super.key});

  @override
  State<OnboardingBasicsScreen> createState() => _OnboardingBasicsScreenState();
}

class _OnboardingBasicsScreenState extends State<OnboardingBasicsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = 'Food & Beverage';

  final List<String> _categories = [
    'Food & Beverage',
    'Fashion & Apparel',
    'Fitness & Health',
    'Salon & Spa',
    'Automotive',
    'Retail Shop',
    'Entertainment',
  ];

  @override
  void initState() {
    super.initState();
    final state = OnboardingStateController.instance;
    _nameController.text = state.name;
    _phoneController.text = state.phone;
    _descController.text = state.description;
    if (_categories.contains(state.category)) {
      _selectedCategory = state.category;
    }
    // Pre-fill contact email from the user's account email if not already set
    if (state.email.isNotEmpty) {
      _emailController.text = state.email;
    } else {
      _prefillEmailFromAccount();
    }
  }

  Future<void> _prefillEmailFromAccount() async {
    final result = await getIt<AuthRepository>().getMe();
    if (mounted && result.isSuccess) {
      final userEmail = result.dataOrThrow.account.email;
      if (_emailController.text.isEmpty) {
        setState(() {
          _emailController.text = userEmail;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState!.validate()) {
      final state = OnboardingStateController.instance;
      state.name = _nameController.text.trim();
      state.email = _emailController.text.trim();
      state.phone = _phoneController.text.trim();
      state.category = _selectedCategory;
      state.description = _descController.text.trim();
      
      context.push('/onboarding/location');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isReadOnly = OnboardingStateController.instance.isViewOnly;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          isReadOnly ? 'Submitted Basics (Pending)' : 'List Your Business',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            OnboardingStateController.instance.clear();
            context.pop();
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const BusinessStepper(currentStep: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isReadOnly ? 'Submitted business details' : 'Tell us about your business',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        isReadOnly 
                            ? 'Review of your submitted business application basics.'
                            : 'Create your business profile in 4 simple steps.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      
                      // Business Name Field
                      _buildLabel('Business Name *', theme),
                      TextFormField(
                        controller: _nameController,
                        readOnly: isReadOnly,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration('e.g. The Grand Cafe', theme, isDark),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Business name is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.5.h),
                      
                      // Business Contact Email Field
                      _buildLabel('Contact Email *', theme),
                      TextFormField(
                        controller: _emailController,
                        readOnly: isReadOnly,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration('contact@business.com', theme, isDark),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                          if (!regex.hasMatch(value.trim())) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 0.8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 12.sp,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                          SizedBox(width: 1.5.w),
                          Expanded(
                            child: Text(
                              'This is the public contact email for your business. Your account email is used for login.',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.5.h),
                      
                      // Primary Phone Field
                      _buildLabel('Primary Phone *', theme),
                      TextFormField(
                        controller: _phoneController,
                        readOnly: isReadOnly,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration('+91 98765 43210', theme, isDark),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Phone number is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.5.h),
                      
                      // Category Field
                      _buildLabel('Primary Category *', theme),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration('Select category', theme, isDark),
                        items: _categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category, style: TextStyle(color: theme.colorScheme.onSurface)),
                          );
                        }).toList(),
                        onChanged: isReadOnly ? null : (val) {
                          if (val != null) {
                            setState(() {
                              _selectedCategory = val;
                            });
                          }
                        },
                      ),
                      SizedBox(height: 2.5.h),
                      
                      // Short Description Field
                      _buildLabel('Short Description *', theme),
                      TextFormField(
                        controller: _descController,
                        readOnly: isReadOnly,
                        maxLines: 4,
                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                        decoration: _buildInputDecoration('What makes your business special?', theme, isDark),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Short description is required';
                          }
                          if (value.trim().length < 10) {
                            return 'Description should be at least 10 characters';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 4.h),
                      
                      // Action buttons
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
                            borderRadius: BorderRadius.circular(16.sp),
                          ),
                          child: ElevatedButton(
                            onPressed: _onNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.sp),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Continue',
                                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 2.w),
                                Icon(Icons.arrow_forward_ios, size: 14.sp),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, ThemeData theme, bool isDark) {
    final activeBorderColor = theme.colorScheme.primary;
    final defaultBorderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0);
    
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 14.sp,
        color: isDark ? Colors.grey[600] : Colors.grey[400],
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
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
        borderSide: BorderSide(color: activeBorderColor, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.sp),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.sp),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2.0),
      ),
    );
  }
}
