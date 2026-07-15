import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../widgets/business_stepper.dart';
import '../bloc/onboarding_state_controller.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

class OnboardingDetailsScreen extends StatefulWidget {
  const OnboardingDetailsScreen({super.key});

  @override
  State<OnboardingDetailsScreen> createState() => _OnboardingDetailsScreenState();
}

class _OnboardingDetailsScreenState extends State<OnboardingDetailsScreen> {
  bool _parkingAvailable = false;
  bool _valetParkingAvailable = false;
  final List<String> _selectedAmenities = [];

  final TextEditingController _parkingSlotsController = TextEditingController();
  final TextEditingController _valetCapacityController = TextEditingController();

  final List<String> _amenitiesOptions = [
    'WiFi',
    'Air Conditioning',
    'Wheelchair Accessible',
    'Card Payment',
    'Pet Friendly',
  ];

  @override
  void initState() {
    super.initState();
    final state = OnboardingStateController.instance;
    _parkingAvailable = state.parkingAvailable;
    _valetParkingAvailable = state.valetParkingAvailable;
    
    if (state.parkingSlots != null) {
      _parkingSlotsController.text = state.parkingSlots.toString();
    }
    if (state.valetCapacity != null) {
      _valetCapacityController.text = state.valetCapacity.toString();
    }
    
    _selectedAmenities.addAll(state.amenities);
  }

  @override
  void dispose() {
    _parkingSlotsController.dispose();
    _valetCapacityController.dispose();
    super.dispose();
  }

  void _onNext() {
    final state = OnboardingStateController.instance;
    state.parkingAvailable = _parkingAvailable;
    state.parkingSlots = _parkingAvailable ? int.tryParse(_parkingSlotsController.text) : null;
    state.valetParkingAvailable = _parkingAvailable && _valetParkingAvailable;
    state.valetCapacity = (_parkingAvailable && _valetParkingAvailable)
        ? int.tryParse(_valetCapacityController.text)
        : null;
    state.amenities = List.from(_selectedAmenities);
    
    context.push('/onboarding/media');
  }

  void _onBack() {
    final state = OnboardingStateController.instance;
    state.parkingAvailable = _parkingAvailable;
    state.parkingSlots = _parkingAvailable ? int.tryParse(_parkingSlotsController.text) : null;
    state.valetParkingAvailable = _parkingAvailable && _valetParkingAvailable;
    state.valetCapacity = (_parkingAvailable && _valetParkingAvailable)
        ? int.tryParse(_valetCapacityController.text)
        : null;
    state.amenities = List.from(_selectedAmenities);
    
    context.pop();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isReadOnly = OnboardingStateController.instance.isViewOnly;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          isReadOnly ? 'Submitted Details (Pending)' : 'Details & Amenities',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: AppBackButton(onPressed: _onBack),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const BusinessStepper(currentStep: 3),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isReadOnly ? 'Submitted configuration' : 'Details & Parking Configuration',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      isReadOnly
                          ? 'Review of your submitted parking configuration and amenities.'
                          : 'Configure extra amenities and parking discoverability options for your customers.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    
                    // Smart Parking Discovery card
                    Container(
                      padding: EdgeInsets.all(5.w),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF242424) : Colors.white,
                        borderRadius: BorderRadius.circular(20.sp),
                        border: Border.all(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10.sp),
                                ),
                                child: Icon(
                                  Icons.local_parking_rounded,
                                  color: theme.colorScheme.primary,
                                  size: 18.sp,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                'Smart Parking Discovery',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15.sp,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'We provide parking for customers',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              'Increases discoverability for drivers nearby.',
                              style: TextStyle(
                                  fontSize: 12.sp,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                            value: _parkingAvailable,
                            activeThumbColor: theme.colorScheme.primary,
                            onChanged: isReadOnly ? null : (val) {
                              setState(() {
                                _parkingAvailable = val;
                              });
                            },
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: _parkingAvailable
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 2.h),
                                      _buildLabel('Available Parking Slots *', theme),
                                      TextFormField(
                                        controller: _parkingSlotsController,
                                        readOnly: isReadOnly,
                                        keyboardType: TextInputType.number,
                                        style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                                        decoration: _buildInputDecoration('e.g. 50', theme, isDark),
                                      ),
                                      SizedBox(height: 2.h),
                                      SwitchListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          'Valet Parking Available',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Let customers know if valet service is provided.',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                          ),
                                        ),
                                        value: _valetParkingAvailable,
                                        activeThumbColor: theme.colorScheme.primary,
                                        onChanged: isReadOnly ? null : (val) {
                                          setState(() {
                                            _valetParkingAvailable = val;
                                          });
                                        },
                                      ),
                                      AnimatedSize(
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                        child: _valetParkingAvailable
                                            ? Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(height: 2.h),
                                                  _buildLabel('Valet Capacity *', theme),
                                                  TextFormField(
                                                    controller: _valetCapacityController,
                                                    readOnly: isReadOnly,
                                                    keyboardType: TextInputType.number,
                                                    style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                                                    decoration: _buildInputDecoration('e.g. 20 Vehicles', theme, isDark),
                                                  ),
                                                ],
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    
                    // Operating Amenities section
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 16.sp,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Operating Amenities',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 15.sp,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    
                    // Wrap of filter chips
                    Wrap(
                      spacing: 3.w,
                      runSpacing: 1.5.h,
                      children: _amenitiesOptions.map((amenity) {
                        final isSelected = _selectedAmenities.contains(amenity);
                        return FilterChip(
                          showCheckmark: false,
                          label: Text(amenity),
                          labelStyle: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected
                                ? (isDark ? Colors.black : Colors.black87)
                                : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          selected: isSelected,
                          onSelected: isReadOnly ? null : (selected) {
                            setState(() {
                              if (selected) {
                                _selectedAmenities.add(amenity);
                              } else {
                                _selectedAmenities.remove(amenity);
                              }
                            });
                          },
                          selectedColor: theme.brightness == Brightness.light
                              ? const Color(0xFFFACC15) // Yellow-400
                              : theme.colorScheme.primary,
                          backgroundColor: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF1F5F9),
                          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.sp),
                            side: BorderSide(
                              color: isSelected
                                  ? (isDark ? theme.colorScheme.primary : const Color(0xFFEAB308))
                                  : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0)),
                              width: 1.2,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 6.h),
                    
                    // Action Buttons
                    Row(
                      children: [
                        // Back Button
                        Expanded(
                          child: SizedBox(
                            height: 6.h,
                            child: ElevatedButton(
                              onPressed: _onBack,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
                                foregroundColor: isDark ? Colors.white : Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.sp),
                                  side: BorderSide(
                                    color: isDark ? const Color(0xFF3F3F46) : const Color(0xFFE2E8F0),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              child: Text(
                                  'Back',
                                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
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
                                onPressed: _onNext,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.sp),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Continue',
                                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(width: 1.5.w),
                                    Icon(Icons.arrow_forward_ios, size: 13.sp),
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
          ],
        ),
      ),
    );
  }
}
