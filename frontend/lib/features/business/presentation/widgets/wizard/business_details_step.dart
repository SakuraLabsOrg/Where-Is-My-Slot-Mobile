import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessDetailsStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const BusinessDetailsStep({super.key, required this.onNext, required this.onBack});

  @override
  State<BusinessDetailsStep> createState() => _BusinessDetailsStepState();
}

class _BusinessDetailsStepState extends State<BusinessDetailsStep> {
  int _parkingSlots = 10;
  int _valetCapacity = 0;
  bool _valetAvailable = false;
  late TextEditingController _openTimeController;
  late TextEditingController _closeTimeController;
  String _petPolicy = 'Not Allowed';

  final List<String> _allAmenities = [
    'Wi-Fi',
    'AC',
    'Washroom',
    'Wheelchair Accessible',
    'Seating Available',
  ];

  final List<String> _allPaymentMethods = [
    'UPI',
    'Credit Card',
    'Debit Card',
    'Cash',
    'Net Banking',
  ];

  final List<String> _allSeatingOptions = [
    'Indoor',
    'Outdoor',
    'Rooftop',
    'Takeaway Only',
  ];

  final List<String> _petPolicies = [
    'Not Allowed',
    'Pets Allowed',
    'Outdoor Only',
  ];

  late List<String> _selectedAmenities;
  late List<String> _selectedPaymentMethods;
  late List<String> _selectedSeating;

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;
    _parkingSlots = state.parkingSlots <= 0 ? 10 : state.parkingSlots;
    _valetCapacity = state.valetCapacity;
    _valetAvailable = state.valetAvailable;
    _openTimeController = TextEditingController(text: state.openTime);
    _closeTimeController = TextEditingController(text: state.closeTime);
    _petPolicy = state.petPolicy.isEmpty ? _petPolicies.first : state.petPolicy;
    _selectedAmenities = List.from(state.amenities);
    _selectedPaymentMethods = List.from(state.paymentMethods);
    _selectedSeating = List.from(state.seating);
  }

  @override
  void dispose() {
    _openTimeController.dispose();
    _closeTimeController.dispose();
    super.dispose();
  }

  void _toggleItem(List<String> targetList, String item) {
    setState(() {
      if (targetList.contains(item)) {
        targetList.remove(item);
      } else {
        targetList.add(item);
      }
    });
  }

  void _submit() {
    context.read<BusinessWizardBloc>().add(
          BusinessWizardDetailsUpdated(
            parkingSlots: _parkingSlots,
            bikeSlots: _parkingSlots * 2,
            valetAvailable: _valetAvailable,
            valetCapacity: _valetCapacity,
            amenities: _selectedAmenities,
            paymentMethods: _selectedPaymentMethods,
            petPolicy: _petPolicy,
            seating: _selectedSeating,
            openTime: _openTimeController.text.trim(),
            closeTime: _closeTimeController.text.trim(),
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
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accentYellow.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.tune_rounded, color: AppColors.accentYellow, size: 24),
                  ),
                  SizedBox(width: 3.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step 3: Hours & Facilities',
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                      Text(
                        'Set operating hours, parking & payment modes',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 2.5.h),

              // Operating Hours Card
              Container(
                padding: EdgeInsets.all(4.5.w),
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
                      'Operating Hours',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _openTimeController,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                            decoration: _buildInputDecoration('Open Time', Icons.access_time_rounded, isDark),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: TextFormField(
                            controller: _closeTimeController,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                            decoration: _buildInputDecoration('Close Time', Icons.access_time_filled_rounded, isDark),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // Parking & Valet Card Container
              Container(
                padding: EdgeInsets.all(4.5.w),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available Car Slots',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                              ),
                            ),
                            Text(
                              'Real-time slots managed on app',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _parkingSlots > 0 ? () => setState(() => _parkingSlots--) : null,
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.accentYellow.withValues(alpha: 0.2),
                                foregroundColor: isDark ? Colors.white : Colors.black87,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.remove_rounded, size: 20),
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              '$_parkingSlots',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            IconButton(
                              onPressed: () => setState(() => _parkingSlots++),
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.accentYellow.withValues(alpha: 0.2),
                                foregroundColor: isDark ? Colors.white : Colors.black87,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 20),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 30),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Valet Service Available',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                      value: _valetAvailable,
                      activeThumbColor: AppColors.primaryText,
                      activeTrackColor: AppColors.accentYellow,
                      inactiveThumbColor: isDark ? Colors.white54 : Colors.grey[600],
                      inactiveTrackColor: isDark ? const Color(0xFF2B2B36) : Colors.grey[300],
                      onChanged: (val) => setState(() => _valetAvailable = val),
                    ),
                    if (_valetAvailable) ...[
                      SizedBox(height: 1.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Valet Capacity', style: TextStyle(fontSize: 13.sp, color: isDark ? Colors.white70 : Colors.black87)),
                          Row(
                            children: [
                              IconButton(
                                onPressed: _valetCapacity > 0 ? () => setState(() => _valetCapacity--) : null,
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.accentYellow.withValues(alpha: 0.2),
                                  foregroundColor: isDark ? Colors.white : Colors.black87,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                icon: const Icon(Icons.remove_rounded, size: 20),
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                '$_valetCapacity',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              IconButton(
                                onPressed: () => setState(() => _valetCapacity++),
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.accentYellow.withValues(alpha: 0.2),
                                  foregroundColor: isDark ? Colors.white : Colors.black87,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 20),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // Payment Modes Card
              Container(
                padding: EdgeInsets.all(4.5.w),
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
                      'Accepted Payment Modes',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.2.h,
                      children: _allPaymentMethods.map((mode) {
                        final isSelected = _selectedPaymentMethods.contains(mode);
                        return FilterChip(
                          avatar: isSelected ? const Icon(Icons.check_rounded, size: 16) : null,
                          label: Text(mode),
                          selected: isSelected,
                          selectedColor: AppColors.accentYellow.withValues(alpha: 0.25),
                          checkmarkColor: AppColors.primaryText,
                          onSelected: (_) => _toggleItem(_selectedPaymentMethods, mode),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // Seating & Pet Policy Card
              Container(
                padding: EdgeInsets.all(4.5.w),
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
                      'Seating Options',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.2.h,
                      children: _allSeatingOptions.map((opt) {
                        final isSelected = _selectedSeating.contains(opt);
                        return FilterChip(
                          avatar: isSelected ? const Icon(Icons.check_rounded, size: 16) : null,
                          label: Text(opt),
                          selected: isSelected,
                          selectedColor: AppColors.accentYellow.withValues(alpha: 0.25),
                          checkmarkColor: AppColors.primaryText,
                          onSelected: (_) => _toggleItem(_selectedSeating, opt),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 2.h),

                    Text(
                      'Pet Policy',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    DropdownButtonFormField<String>(
                      initialValue: _petPolicy,
                      dropdownColor: isDark ? const Color(0xFF2A2A35) : Colors.white,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13.5.sp),
                      decoration: _buildInputDecoration('Select Pet Policy', Icons.pets_rounded, isDark),
                      items: _petPolicies
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _petPolicy = val ?? _petPolicy),
                    ),
                    SizedBox(height: 2.h),

                    Text(
                      'Additional Amenities',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.2.h,
                      children: _allAmenities.map((amenity) {
                        final isSelected = _selectedAmenities.contains(amenity);
                        return FilterChip(
                          avatar: isSelected ? const Icon(Icons.check_rounded, size: 16) : null,
                          label: Text(amenity),
                          selected: isSelected,
                          selectedColor: AppColors.accentYellow.withValues(alpha: 0.25),
                          checkmarkColor: AppColors.primaryText,
                          onSelected: (_) => _toggleItem(_selectedAmenities, amenity),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Navigation Footer Buttons
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 5.2.h,
                  child: OutlinedButton(
                    onPressed: widget.onBack,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
                      foregroundColor: isDark ? Colors.white : Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Back', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: SizedBox(
                  height: 5.2.h,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentYellow,
                      foregroundColor: AppColors.primaryText,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Next: Media & Verification', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon, bool isDark) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : AppColors.border,
        width: 1.2,
      ),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? Colors.white38 : Colors.black38,
        fontSize: 13.5.sp,
      ),
      prefixIcon: Icon(icon, color: isDark ? Colors.white60 : Colors.black54, size: 20),
      filled: true,
      fillColor: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentYellow, width: 1.8),
      ),
    );
  }
}
