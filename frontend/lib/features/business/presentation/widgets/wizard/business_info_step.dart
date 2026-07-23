import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessInfoStep extends StatefulWidget {
  final VoidCallback onNext;

  const BusinessInfoStep({
    super.key,
    required this.onNext,
  });

  @override
  State<BusinessInfoStep> createState() => _BusinessInfoStepState();
}

class _BusinessInfoStepState extends State<BusinessInfoStep> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _taglineController;
  late TextEditingController _descController;
  late TextEditingController _contactPersonController;
  late TextEditingController _establishedYearController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _emailController;
  late TextEditingController _websiteController;
  late TextEditingController _gstController;

  String _selectedCategory = 'Retail & Shopping';

  final List<String> _categories = [
    'Retail & Shopping',
    'Food & Dining',
    'Beauty & Wellness',
    'Health & Medical',
    'Automotive & Vehicle Care',
    'Entertainment & Sports',
    'Services & Repairs',
    'Education & Training',
    'Hotel & Lodging',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;

    _nameController = TextEditingController(text: state.name);
    _taglineController = TextEditingController(text: state.tagline);
    _descController = TextEditingController(text: state.description);
    _contactPersonController = TextEditingController(text: state.contactPerson);
    _establishedYearController = TextEditingController(text: state.establishedYear);
    
    // Clean raw 10-digit phone if stored with +91 prefix
    String cleanPhone = state.phone;
    if (cleanPhone.startsWith('+91')) {
      cleanPhone = cleanPhone.substring(3).trim();
    } else if (cleanPhone.startsWith('91') && cleanPhone.length == 12) {
      cleanPhone = cleanPhone.substring(2).trim();
    }
    _phoneController = TextEditingController(text: cleanPhone);

    String cleanWhatsapp = state.whatsapp;
    if (cleanWhatsapp.startsWith('+91')) {
      cleanWhatsapp = cleanWhatsapp.substring(3).trim();
    } else if (cleanWhatsapp.startsWith('91') && cleanWhatsapp.length == 12) {
      cleanWhatsapp = cleanWhatsapp.substring(2).trim();
    }
    _whatsappController = TextEditingController(text: cleanWhatsapp);

    _emailController = TextEditingController(text: state.email);
    _websiteController = TextEditingController(text: state.website);
    _gstController = TextEditingController(text: state.gst);

    _selectedCategory = _categories.contains(state.category)
        ? state.category
        : _categories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    _descController.dispose();
    _contactPersonController.dispose();
    _establishedYearController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  String _formatPhone(String raw) {
    if (raw.trim().isEmpty) return '';
    var clean = raw.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (clean.startsWith('+91')) return clean;
    if (clean.startsWith('91') && clean.length == 12) return '+$clean';
    return '+91$clean';
  }

  String? _validatePhone(String? v, {bool required = true}) {
    if (v == null || v.trim().isEmpty) {
      return required ? 'Phone number is required' : null;
    }
    var clean = v.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (clean.startsWith('+91')) {
      clean = clean.substring(3);
    } else if (clean.startsWith('91') && clean.length == 12) {
      clean = clean.substring(2);
    }
    if (clean.length != 10 || !RegExp(r'^\d{10}$').hasMatch(clean)) {
      return 'Please enter a valid 10-digit mobile number';
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<BusinessWizardBloc>().add(
        BusinessWizardInfoUpdated(
          name: _nameController.text.trim(),
          tagline: _taglineController.text.trim(),
          category: _selectedCategory,
          subCategory: '',
          description: _descController.text.trim(),
          contactPerson: _contactPersonController.text.trim(),
          gst: _gstController.text.trim(),
          establishedYear: _establishedYearController.text.trim(),
          phone: _formatPhone(_phoneController.text),
          whatsapp: _formatPhone(_whatsappController.text),
          email: _emailController.text.trim(),
          website: _websiteController.text.trim(),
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
                // Card Container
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
                // Header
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
                          'Step 1: Business Basics',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                          ),
                        ),
                        Text(
                          'Enter store details and contact info',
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

                _buildFieldLabel('Business Name *', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'e.g. Metro Fashion Hub',
                    Icons.business_rounded,
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Business name is required' : null,
                ),
                SizedBox(height: 2.h),

                _buildFieldLabel('Tagline / Catchphrase', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _taglineController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'e.g. Best styles under one roof',
                    Icons.short_text_rounded,
                    isDark,
                  ),
                ),
                SizedBox(height: 2.h),

                _buildFieldLabel('Category *', isDark),
                SizedBox(height: 0.8.h),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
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
                  onChanged: (val) => setState(() => _selectedCategory = val ?? _selectedCategory),
                ),
                SizedBox(height: 2.h),

                // Contact Person Name (Full Width)
                _buildFieldLabel('Contact Person Name', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _contactPersonController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'e.g. John Doe',
                    Icons.person_outline_rounded,
                    isDark,
                  ),
                ),
                SizedBox(height: 2.h),

                // Est. Year (Full Width to ensure zero truncation)
                _buildFieldLabel('Est. Year', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _establishedYearController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'e.g. 2024',
                    Icons.calendar_today_rounded,
                    isDark,
                  ),
                ),
                SizedBox(height: 2.h),

                _buildFieldLabel('Business Description', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'Tell customers what services or products you offer...',
                    Icons.description_rounded,
                    isDark,
                  ),
                ),
                SizedBox(height: 2.h),

                // Phone Number with fixed +91 prefix and 10/10 counter
                _buildFieldLabel('Phone Number *', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                    return Text(
                      '$currentLength/10',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildPhoneDecoration('9876543210', Icons.phone_rounded, isDark),
                  validator: (v) => _validatePhone(v, required: true),
                ),
                SizedBox(height: 1.5.h),

                // WhatsApp Number with fixed +91 prefix and 10/10 counter
                _buildFieldLabel('WhatsApp Number', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _whatsappController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                    return Text(
                      '$currentLength/10',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildPhoneDecoration('9876543210', Icons.chat_outlined, isDark),
                  validator: (v) => _validatePhone(v, required: false),
                ),
                SizedBox(height: 1.5.h),

                _buildFieldLabel('Business Email *', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'contact@business.com',
                    Icons.email_rounded,
                    isDark,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email address is required';
                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email address';
                    return null;
                  },
                ),
                SizedBox(height: 2.h),

                _buildFieldLabel('Website URL (Optional)', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _websiteController,
                  keyboardType: TextInputType.url,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    'https://www.mybusiness.com',
                    Icons.language_rounded,
                    isDark,
                  ),
                ),
                SizedBox(height: 2.h),

                _buildFieldLabel('GSTIN / Tax ID (Optional)', isDark),
                SizedBox(height: 0.8.h),
                TextFormField(
                  controller: _gstController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration(
                    '29ABCDE1234F1Z5',
                    Icons.receipt_long_rounded,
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
                  'Next: Location Details',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                label: const Icon(Icons.arrow_forward_rounded, size: 20),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentYellow,
                  foregroundColor: AppColors.primaryText,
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

  InputDecoration _buildPhoneDecoration(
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
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isDark ? Colors.white60 : Colors.black54, size: 18),
            const SizedBox(width: 8),
            Text(
              '+91',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5.sp,
                color: isDark ? AppColors.accentYellow : Colors.black87,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 18,
              width: 1,
              color: isDark ? Colors.white24 : Colors.black26,
            ),
          ],
        ),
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
