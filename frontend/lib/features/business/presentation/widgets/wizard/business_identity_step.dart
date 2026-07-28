import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessIdentityStep extends StatefulWidget {
  final VoidCallback onNext;

  const BusinessIdentityStep({
    super.key,
    required this.onNext,
  });

  @override
  State<BusinessIdentityStep> createState() => _BusinessIdentityStepState();
}

class _BusinessIdentityStepState extends State<BusinessIdentityStep> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _taglineController;
  late TextEditingController _descController;

  String? _selectedCategory;
  String? _selectedYear;

  final List<String> _categories = [
    'Restaurant',
    'Retail',
    'Service',
    'Health',
  ];

  late final List<String> _years = List.generate(
    DateTime.now().year - 1900 + 1,
    (index) => (DateTime.now().year - index).toString(),
  );

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;

    _nameController = TextEditingController(text: state.name);
    _taglineController = TextEditingController(text: state.tagline);
    _descController = TextEditingController(text: state.description);

    if (_categories.contains(state.category)) {
      _selectedCategory = state.category;
    } else {
      _selectedCategory = null;
    }

    if (_years.contains(state.establishedYear)) {
      _selectedYear = state.establishedYear;
    } else {
      _selectedYear = null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<BusinessWizardBloc>().add(
        BusinessWizardIdentityUpdated(
          name: _nameController.text.trim(),
          tagline: _taglineController.text.trim(),
          category: _selectedCategory ?? '',
          description: _descController.text.trim(),
          establishedYear: _selectedYear ?? '',
        ),
      );
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              children: [
                // Container Card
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
                      // Step Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.accentYellow.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.accentYellow,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Core Business Identity',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                ),
                              ),
                              Text(
                                'Complete your business profile',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      // Business Name * (With Validation)
                      _buildFieldLabel('Business Name *', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _nameController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration(
                          'Legal or Trade Name',
                          Icons.business_rounded,
                          isDark,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Business name is required';
                          }
                          if (v.trim().length < 2) {
                            return 'Business name must be at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.h),

                      // Tagline / Catchphrase
                      _buildFieldLabel('Tagline / Catchphrase', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _taglineController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration(
                          'e.g. Best Coffee in Town',
                          Icons.short_text_rounded,
                          isDark,
                        ),
                      ),
                      SizedBox(height: 2.h),

                      // Primary Category * & Established Year Side-by-Side Dropdowns
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Primary Category *', isDark),
                                SizedBox(height: 0.8.h),
                                DropdownButtonFormField<String>(
                                  menuMaxHeight: 200,
                                  initialValue: _selectedCategory,
                                  hint: Text(
                                    'Select Category',
                                    style: TextStyle(
                                      color: isDark ? Colors.white38 : Colors.black38,
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                  isExpanded: true,
                                  dropdownColor: isDark ? const Color(0xFF2A2A35) : Colors.white,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black87,
                                    fontSize: 13.5.sp,
                                  ),
                                  decoration: _buildInputDecoration(
                                    'Category',
                                    Icons.category_rounded,
                                    isDark,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Category is required';
                                    }
                                    return null;
                                  },
                                  items: _categories
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(
                                            c,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isDark ? Colors.white : Colors.black87,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedCategory = val);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Established Year', isDark),
                                SizedBox(height: 0.8.h),
                                DropdownButtonFormField<String>(
                                  menuMaxHeight: 200,
                                  initialValue: _selectedYear,
                                  hint: Text(
                                    'Select Year',
                                    style: TextStyle(
                                      color: isDark ? Colors.white38 : Colors.black38,
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                  isExpanded: true,
                                  dropdownColor: isDark ? const Color(0xFF2A2A35) : Colors.white,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black87,
                                    fontSize: 13.5.sp,
                                  ),
                                  decoration: _buildInputDecoration(
                                    'Year',
                                    Icons.calendar_today_rounded,
                                    isDark,
                                  ),
                                  items: _years
                                      .map(
                                        (y) => DropdownMenuItem(
                                          value: y,
                                          child: Text(
                                            y,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isDark ? Colors.white : Colors.black87,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedYear = val);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      // Detailed Description
                      _buildFieldLabel('Detailed Description', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration(
                          'Brief history and specialties',
                          Icons.description_rounded,
                          isDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Next Action Button Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
            child: SizedBox(
              height: 5.5.h,
              width: double.infinity,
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
    );
  }

  Widget _buildFieldLabel(String label, bool isDark) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    String hint,
    IconData icon,
    bool isDark,
  ) {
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
      prefixIcon: Icon(
        icon,
        color: isDark ? Colors.white60 : Colors.black54,
        size: 20,
      ),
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
