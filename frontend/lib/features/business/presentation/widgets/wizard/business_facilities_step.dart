import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessFacilitiesStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const BusinessFacilitiesStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<BusinessFacilitiesStep> createState() => _BusinessFacilitiesStepState();
}

class _BusinessFacilitiesStepState extends State<BusinessFacilitiesStep> {
  bool _providesParking = false;
  late TextEditingController _slotsController;
  int _parkingSlots = 0;
  bool _valetAvailable = false;
  int _valetCapacity = 0;

  final List<String> _allAmenities = [
    'WiFi',
    'AC',
    'Wheelchair Accessible',
    'Smoking Zone',
    'Washroom',
    'Seating Available',
  ];

  final List<String> _allPaymentModes = [
    'Cash',
    'Credit/Debit Cards',
    'UPI / Google Pay',
    'Cheque',
    'Net Banking',
  ];

  late List<String> _selectedAmenities;
  late List<String> _selectedPaymentModes;

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;
    _providesParking = state.providesParking;
    _parkingSlots = state.parkingSlots;
    _slotsController = TextEditingController(text: _parkingSlots <= 0 ? '' : _parkingSlots.toString());
    _valetAvailable = state.valetAvailable;
    _valetCapacity = state.valetCapacity;
    _selectedAmenities = List.from(state.amenities);
    _selectedPaymentModes = List.from(state.paymentMethods);
  }

  @override
  void dispose() {
    _slotsController.dispose();
    super.dispose();
  }

  void _toggleAmenity(String amenity) {
    setState(() {
      if (_selectedAmenities.contains(amenity)) {
        _selectedAmenities.remove(amenity);
      } else {
        _selectedAmenities.add(amenity);
      }
    });
  }

  void _togglePaymentMode(String mode) {
    setState(() {
      if (_selectedPaymentModes.contains(mode)) {
        _selectedPaymentModes.remove(mode);
      } else {
        _selectedPaymentModes.add(mode);
      }
    });
  }

  void _submit() {
    final parsedSlots = int.tryParse(_slotsController.text.trim()) ?? _parkingSlots;

    context.read<BusinessWizardBloc>().add(
      BusinessWizardFacilitiesUpdated(
        providesParking: _providesParking,
        parkingSlots: _providesParking ? parsedSlots : 0,
        valetAvailable: _providesParking ? _valetAvailable : false,
        valetCapacity: _providesParking ? _valetCapacity : 0,
        amenities: _selectedAmenities,
        paymentMethods: _selectedPaymentModes,
      ),
    );
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            children: [
              // Page Title Header
              Text(
                'Facilities, Parking & Payment',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              SizedBox(height: 2.5.h),

              // Smart Parking Integration Container Card
              Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E26) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? AppColors.accentYellow.withValues(alpha: 0.4) : AppColors.accentYellow,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentYellow.withValues(alpha: 0.08),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        const Icon(
                          Icons.directions_car_rounded,
                          color: AppColors.accentYellow,
                          size: 22,
                        ),
                        SizedBox(width: 2.5.w),
                        Text(
                          'Smart Parking Integration',
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.8.h),

                    // Toggle Checkbox: We provide parking for customers
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _providesParking = !_providesParking;
                          if (_providesParking && (_slotsController.text.trim().isEmpty || _slotsController.text.trim() == '0')) {
                            _slotsController.text = '10';
                          }
                        });
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: _providesParking ? AppColors.accentYellow : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _providesParking
                                    ? AppColors.accentYellow
                                    : (isDark ? Colors.white54 : Colors.black45),
                                width: 2,
                              ),
                            ),
                            child: _providesParking
                                ? const Icon(Icons.check, size: 16, color: AppColors.primaryText)
                                : null,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'We provide parking for customers',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Parking Details (Only when parking is provided)
                    if (_providesParking)
                      Padding(
                        padding: EdgeInsets.only(top: 2.5.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Total Slots Number Box
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Slots',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white70 : Colors.black.withValues(alpha: 0.7),
                                  ),
                                ),
                                SizedBox(height: 0.8.h),
                                Container(
                                  width: 38.w,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF16161D) : const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF333342) : const Color(0xFFD1D5DB),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _slotsController,
                                          keyboardType: TextInputType.number,
                                          style: TextStyle(
                                            color: isDark ? Colors.white : Colors.black87,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15.sp,
                                          ),
                                          textAlign: TextAlign.center,
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              int val = int.tryParse(_slotsController.text) ?? 0;
                                              val++;
                                              setState(() {
                                                _slotsController.text = val.toString();
                                              });
                                            },
                                            child: Icon(
                                              Icons.arrow_drop_up_rounded,
                                              size: 22,
                                              color: isDark ? Colors.white60 : Colors.black54,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              int val = int.tryParse(_slotsController.text) ?? 0;
                                              if (val > 0) val--;
                                              setState(() {
                                                _slotsController.text = val.toString();
                                              });
                                            },
                                            child: Icon(
                                              Icons.arrow_drop_down_rounded,
                                              size: 22,
                                              color: isDark ? Colors.white60 : Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 6.w),

                            // Valet Parking Checkbox
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _valetAvailable = !_valetAvailable;
                                  });
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: _valetAvailable ? AppColors.accentYellow : Colors.transparent,
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: _valetAvailable
                                              ? AppColors.accentYellow
                                              : (isDark ? Colors.white54 : Colors.black45),
                                          width: 1.8,
                                        ),
                                      ),
                                      child: _valetAvailable
                                          ? const Icon(Icons.check, size: 14, color: AppColors.primaryText)
                                          : null,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Valet Parking',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 3.5.h),

              // Section 2: Amenities
              Text(
                'Amenities',
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              SizedBox(height: 1.5.h),
              Wrap(
                spacing: 2.5.w,
                runSpacing: 1.2.h,
                children: _allAmenities.map((amenity) {
                  final isSelected = _selectedAmenities.contains(amenity);
                  return GestureDetector(
                    onTap: () => _toggleAmenity(amenity),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentYellow.withValues(alpha: 0.15)
                            : (isDark ? const Color(0xFF1E1E26) : const Color(0xFFF3F4F6)),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentYellow
                              : (isDark ? const Color(0xFF333342) : const Color(0xFFE5E7EB)),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        amenity,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? (isDark ? AppColors.accentYellow : Colors.black)
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 3.5.h),

              // Section 3: Payment Modes Accepted
              Text(
                'Payment Modes Accepted',
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              SizedBox(height: 1.5.h),
              Wrap(
                spacing: 2.5.w,
                runSpacing: 1.2.h,
                children: _allPaymentModes.map((mode) {
                  final isSelected = _selectedPaymentModes.contains(mode);
                  return GestureDetector(
                    onTap: () => _togglePaymentMode(mode),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentYellow.withValues(alpha: 0.15)
                            : (isDark ? const Color(0xFF1E1E26) : const Color(0xFFF3F4F6)),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentYellow
                              : (isDark ? const Color(0xFF333342) : const Color(0xFFE5E7EB)),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        mode,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? (isDark ? AppColors.accentYellow : Colors.black)
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        // Navigation Footer Buttons
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back', style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : AppColors.primaryText,
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    width: 1.2,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.6.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: SizedBox(
                  height: 5.5.h,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Text(
                      'Continue',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    label: const Icon(Icons.arrow_forward_rounded, size: 20),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentYellow,
                      foregroundColor: AppColors.primaryText,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
