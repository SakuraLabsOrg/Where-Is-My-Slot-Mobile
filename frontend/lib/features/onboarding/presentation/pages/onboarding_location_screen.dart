import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../widgets/business_stepper.dart';
import '../bloc/onboarding_state_controller.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

class OnboardingLocationScreen extends StatefulWidget {
  const OnboardingLocationScreen({super.key});

  @override
  State<OnboardingLocationScreen> createState() =>
      _OnboardingLocationScreenState();
}

class _OnboardingLocationScreenState extends State<OnboardingLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = OnboardingStateController.instance;
    _addressController.text = state.address;
    _cityController.text = state.city;
    _stateController.text = state.state;
    _pincodeController.text = state.pincode;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState!.validate()) {
      final state = OnboardingStateController.instance;
      state.address = _addressController.text.trim();
      state.city = _cityController.text.trim();
      state.state = _stateController.text.trim();
      state.pincode = _pincodeController.text.trim();

      context.push('/onboarding/details');
    }
  }

  void _onBack() {
    final state = OnboardingStateController.instance;
    state.address = _addressController.text.trim();
    state.city = _cityController.text.trim();
    state.state = _stateController.text.trim();
    state.pincode = _pincodeController.text.trim();

    context.pop();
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
          isReadOnly ? 'Submitted Location (Pending)' : 'Business Location',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: AppBackButton(onPressed: _onBack),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const BusinessStepper(currentStep: 2),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isReadOnly
                            ? 'Submitted location'
                            : 'Where is your business located?',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        isReadOnly
                            ? 'Review of your submitted business application location.'
                            : 'Customers will use this information to locate and navigate to your business.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),

                      // Street Address
                      _buildLabel('Address *', theme),
                      TextFormField(
                        controller: _addressController,
                        readOnly: isReadOnly,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: theme.colorScheme.onSurface,
                        ),
                        decoration: _buildInputDecoration(
                          'e.g. 12, Brigade Road',
                          theme,
                          isDark,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Address is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.5.h),

                      // City
                      _buildLabel('City *', theme),
                      TextFormField(
                        controller: _cityController,
                        readOnly: isReadOnly,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: theme.colorScheme.onSurface,
                        ),
                        decoration: _buildInputDecoration(
                          'e.g. Bengaluru',
                          theme,
                          isDark,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'City is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.5.h),

                      // State & Pincode side-by-side
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('State *', theme),
                                TextFormField(
                                  controller: _stateController,
                                  readOnly: isReadOnly,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  decoration: _buildInputDecoration(
                                    'Karnataka',
                                    theme,
                                    isDark,
                                  ),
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
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Pincode *', theme),
                                TextFormField(
                                  controller: _pincodeController,
                                  readOnly: isReadOnly,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  decoration: _buildInputDecoration(
                                    '560001',
                                    theme,
                                    isDark,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    if (value.trim().length < 5) {
                                      return 'Too short';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),

                      // Action buttons
                      Row(
                        children: [
                          // Back Button
                          Expanded(
                            child: SizedBox(
                              height: 6.h,
                              child: ElevatedButton(
                                onPressed: _onBack,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark
                                      ? const Color(0xFF2A2A2A)
                                      : const Color(0xFFF1F5F9),
                                  foregroundColor: isDark
                                      ? Colors.white
                                      : Colors.black,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.sp),
                                    side: BorderSide(
                                      color: isDark
                                          ? const Color(0xFF3F3F46)
                                          : const Color(0xFFE2E8F0),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Back',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          // Continue Button
                          Expanded(
                            child: SizedBox(
                              height: 6.h,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: theme.brightness == Brightness.light
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFFFACC15),
                                            Color(0xFFEAB308),
                                          ],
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
                                  onPressed: _onNext,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.black,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        14.sp,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Continue',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 1.5.w),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        size: 13.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

  InputDecoration _buildInputDecoration(
    String hint,
    ThemeData theme,
    bool isDark,
  ) {
    final activeBorderColor = theme.colorScheme.primary;
    final defaultBorderColor = isDark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFE2E8F0);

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
