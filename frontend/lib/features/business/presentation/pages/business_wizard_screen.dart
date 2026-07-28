import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/business_wizard_bloc.dart';
import '../widgets/wizard/business_identity_step.dart';
import '../widgets/wizard/business_contact_step.dart';
import '../widgets/wizard/business_location_step.dart';
import '../widgets/wizard/business_timings_step.dart';
import '../widgets/wizard/business_facilities_step.dart';
import '../widgets/wizard/business_uploads_step.dart';
import '../widgets/wizard/business_review_step.dart';

class BusinessWizardScreen extends StatefulWidget {
  const BusinessWizardScreen({super.key});

  @override
  State<BusinessWizardScreen> createState() => _BusinessWizardScreenState();
}

class _BusinessWizardScreenState extends State<BusinessWizardScreen> {
  int _currentStep = 1;

  final List<Map<String, dynamic>> _steps = const [
    {'title': 'Identity', 'icon': Icons.storefront_rounded},
    {'title': 'Contact', 'icon': Icons.phone_rounded},
    {'title': 'Location', 'icon': Icons.map_rounded},
    {'title': 'Timings', 'icon': Icons.access_time_rounded},
    {'title': 'Facilities', 'icon': Icons.directions_car_rounded},
    {'title': 'Media', 'icon': Icons.photo_library_rounded},
    {'title': 'Review', 'icon': Icons.check_circle_rounded},
  ];

  void _nextStep() {
    if (_currentStep < 7) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/profile');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider(
      create: (context) => BusinessWizardBloc(),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            'List Your Business',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
          ),
          automaticallyImplyLeading: false,
          leading: (_currentStep > 1 || context.canPop())
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _prevStep,
                )
              : null,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(8.h),
            child: _buildModernStepHeader(isDark),
          ),
        ),
        body: SafeArea(
          child: IndexedStack(
            index: _currentStep - 1,
            children: [
              BusinessIdentityStep(onNext: _nextStep),
              BusinessContactStep(onNext: _nextStep, onBack: _prevStep),
              BusinessLocationStep(onNext: _nextStep, onBack: _prevStep),
              BusinessTimingsStep(onNext: _nextStep, onBack: _prevStep),
              BusinessFacilitiesStep(onNext: _nextStep, onBack: _prevStep),
              BusinessUploadsStep(onNext: _nextStep, onBack: _prevStep),
              BusinessReviewStep(onBack: _prevStep),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernStepHeader(bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.2.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_steps.length, (index) {
          final stepNum = index + 1;
          final isCompleted = stepNum < _currentStep;
          final isCurrent = stepNum == _currentStep;

          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? AppColors.accentYellow
                        : (isCompleted
                            ? AppColors.accentYellow.withValues(alpha: 0.25)
                            : (isDark ? const Color(0xFF2C2C35) : const Color(0xFFE5E7EB))),
                    border: isCurrent
                        ? Border.all(color: AppColors.accentYellowDark, width: 2)
                        : null,
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : (_steps[index]['icon'] as IconData),
                    size: 14,
                    color: isCurrent
                        ? AppColors.primaryText
                        : (isCompleted
                            ? (isDark ? AppColors.accentYellow : const Color(0xFFB45309))
                            : (isDark ? Colors.white38 : Colors.black38)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _steps[index]['title'] as String,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                    color: isCurrent
                        ? (isDark ? Colors.white : AppColors.primaryText)
                        : (isDark ? const Color(0xFFB0B0BC) : AppColors.secondaryText),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
