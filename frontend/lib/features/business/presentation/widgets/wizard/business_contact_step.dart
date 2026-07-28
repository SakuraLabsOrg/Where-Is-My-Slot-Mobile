import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessContactStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const BusinessContactStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<BusinessContactStep> createState() => _BusinessContactStepState();
}

class _BusinessContactStepState extends State<BusinessContactStep> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _contactPersonController;
  late TextEditingController _websiteController;
  late TextEditingController _gstController;

  String _phoneCountryCode = '+91';
  String _whatsappCountryCode = '+91';

  static const List<Map<String, String>> _countryCodes = [
    {'name': 'India', 'code': 'IN', 'dial': '+91', 'flag': '🇮🇳'},
    {'name': 'United States', 'code': 'US', 'dial': '+1', 'flag': '🇺🇸'},
    {'name': 'United Kingdom', 'code': 'GB', 'dial': '+44', 'flag': '🇬🇧'},
    {'name': 'Canada', 'code': 'CA', 'dial': '+1-CA', 'flag': '🇨🇦'},
    {'name': 'Australia', 'code': 'AU', 'dial': '+61', 'flag': '🇦🇺'},
    {'name': 'United Arab Emirates', 'code': 'AE', 'dial': '+971', 'flag': '🇦🇪'},
    {'name': 'Saudi Arabia', 'code': 'SA', 'dial': '+966', 'flag': '🇸🇦'},
    {'name': 'Singapore', 'code': 'SG', 'dial': '+65', 'flag': '🇸🇬'},
    {'name': 'Germany', 'code': 'DE', 'dial': '+49', 'flag': '🇩🇪'},
    {'name': 'France', 'code': 'FR', 'dial': '+33', 'flag': '🇫🇷'},
    {'name': 'Qatar', 'code': 'QA', 'dial': '+974', 'flag': '🇶🇦'},
    {'name': 'Oman', 'code': 'OM', 'dial': '+968', 'flag': '🇴🇲'},
    {'name': 'Kuwait', 'code': 'KW', 'dial': '+965', 'flag': '🇰🇼'},
    {'name': 'Bahrain', 'code': 'BH', 'dial': '+973', 'flag': '🇧🇭'},
    {'name': 'Malaysia', 'code': 'MY', 'dial': '+60', 'flag': '🇲🇾'},
    {'name': 'Indonesia', 'code': 'ID', 'dial': '+62', 'flag': '🇮🇩'},
    {'name': 'Japan', 'code': 'JP', 'dial': '+81', 'flag': '🇯🇵'},
    {'name': 'China', 'code': 'CN', 'dial': '+86', 'flag': '🇨🇳'},
    {'name': 'Bangladesh', 'code': 'BD', 'dial': '+880', 'flag': '🇧🇩'},
    {'name': 'Pakistan', 'code': 'PK', 'dial': '+92', 'flag': '🇵🇰'},
    {'name': 'Sri Lanka', 'code': 'LK', 'dial': '+94', 'flag': '🇱🇰'},
    {'name': 'Nepal', 'code': 'NP', 'dial': '+977', 'flag': '🇳🇵'},
  ];

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;

    final phoneData = _parsePhoneAndCountryCode(state.phone);
    _phoneCountryCode = phoneData['code']!;
    _phoneController = TextEditingController(text: phoneData['number']!);

    final whatsappData = _parsePhoneAndCountryCode(state.whatsapp);
    _whatsappCountryCode = whatsappData['code']!;
    _whatsappController = TextEditingController(text: whatsappData['number']!);

    _contactPersonController = TextEditingController(text: state.contactPerson);
    _websiteController = TextEditingController(text: state.website);
    _gstController = TextEditingController(text: state.gst);
  }

  Map<String, String> _parsePhoneAndCountryCode(String raw) {
    if (raw.trim().isEmpty) {
      return {'code': '+91', 'number': ''};
    }
    String clean = raw.trim();
    if (clean.startsWith('+')) {
      final parts = clean.split(' ');
      if (parts.length > 1) {
        return {'code': parts[0], 'number': parts.sublist(1).join('')};
      }
      if (clean.startsWith('+91') && clean.length > 3) {
        return {'code': '+91', 'number': clean.substring(3).trim()};
      }
    }
    return {'code': '+91', 'number': clean.replaceAll(RegExp(r'\D'), '')};
  }

  Map<String, String> _getCountryByDialOrCode(String val) {
    final cleanVal = val.replaceAll('-CA', '');
    return _countryCodes.firstWhere(
      (c) => c['code'] == val || c['dial'] == val || c['dial'] == cleanVal,
      orElse: () => _countryCodes.first,
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _whatsappController.dispose();
    _contactPersonController.dispose();
    _websiteController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  String _formatPhoneWithCode(String code, String rawNumber) {
    final clean = rawNumber.trim().replaceAll(RegExp(r'\D'), '');
    if (clean.isEmpty) return '';
    final cleanCode = code.replaceAll('-CA', '');
    return '$cleanCode $clean';
  }

  String? _validatePhone(String? value, {required bool isRequired}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'Phone number is required' : null;
    }
    final clean = value.trim().replaceAll(RegExp(r'\D'), '');
    if (clean.length != 10) {
      return 'Please enter a valid 10-digit number';
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<BusinessWizardBloc>().add(
        BusinessWizardContactUpdated(
          phone: _formatPhoneWithCode(_phoneCountryCode, _phoneController.text),
          whatsapp: _formatPhoneWithCode(_whatsappCountryCode, _whatsappController.text),
          contactPerson: _contactPersonController.text.trim(),
          website: _websiteController.text.trim(),
          gst: _gstController.text.trim(),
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
                              Icons.phone_rounded,
                              color: AppColors.accentYellow,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Extensive Contact Info',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                ),
                              ),
                              Text(
                                'Enter primary business contact details',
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

                      // Responsive grid/column layout for fields
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 550;
                          if (isWide) {
                            return Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _buildPhoneInput(
                                        label: 'Primary Phone *',
                                        controller: _phoneController,
                                        currentCode: _phoneCountryCode,
                                        onCodeChanged: (code) => setState(() => _phoneCountryCode = code),
                                        isRequired: true,
                                        isDark: isDark,
                                      ),
                                    ),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: _buildPhoneInput(
                                        label: 'WhatsApp Number',
                                        controller: _whatsappController,
                                        currentCode: _whatsappCountryCode,
                                        onCodeChanged: (code) => setState(() => _whatsappCountryCode = code),
                                        isRequired: false,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _buildTextInput(
                                        label: 'Contact Person Name',
                                        controller: _contactPersonController,
                                        hint: 'Manager/Owner Name',
                                        icon: Icons.person_outline_rounded,
                                        isDark: isDark,
                                      ),
                                    ),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: _buildTextInput(
                                        label: 'Website URL',
                                        controller: _websiteController,
                                        hint: 'https://',
                                        icon: Icons.language_rounded,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildPhoneInput(
                                  label: 'Primary Phone *',
                                  controller: _phoneController,
                                  currentCode: _phoneCountryCode,
                                  onCodeChanged: (code) => setState(() => _phoneCountryCode = code),
                                  isRequired: true,
                                  isDark: isDark,
                                ),
                                SizedBox(height: 2.h),
                                _buildPhoneInput(
                                  label: 'WhatsApp Number',
                                  controller: _whatsappController,
                                  currentCode: _whatsappCountryCode,
                                  onCodeChanged: (code) => setState(() => _whatsappCountryCode = code),
                                  isRequired: false,
                                  isDark: isDark,
                                ),
                                SizedBox(height: 2.h),
                                _buildTextInput(
                                  label: 'Contact Person Name',
                                  controller: _contactPersonController,
                                  hint: 'Manager/Owner Name',
                                  icon: Icons.person_outline_rounded,
                                  isDark: isDark,
                                ),
                                SizedBox(height: 2.h),
                                _buildTextInput(
                                  label: 'Website URL',
                                  controller: _websiteController,
                                  hint: 'https://',
                                  icon: Icons.language_rounded,
                                  isDark: isDark,
                                ),
                              ],
                            );
                          }
                        },
                      ),

                      SizedBox(height: 2.h),
                      _buildTextInput(
                        label: 'GSTIN / Tax ID (Optional)',
                        controller: _gstController,
                        hint: '29ABCDE1234F1Z5',
                        icon: Icons.receipt_long_rounded,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action Buttons Bar (Back & Continue)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text(
                    'Back',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? Colors.white : AppColors.primaryText,
                    side: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      width: 1.2,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h),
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

  Widget _buildTextInput({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        SizedBox(height: 0.8.h),
        TextFormField(
          controller: controller,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: _buildInputDecoration(hint, icon, isDark),
        ),
      ],
    );
  }

  Widget _buildPhoneInput({
    required String label,
    required TextEditingController controller,
    required String currentCode,
    required ValueChanged<String> onCodeChanged,
    required bool isRequired,
    required bool isDark,
  }) {
    final currentCountry = _getCountryByDialOrCode(currentCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        SizedBox(height: 0.8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Inline Country Code Dropdown Menu
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  width: 1.2,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentCountry['code'],
                  menuMaxHeight: 220,
                  dropdownColor: isDark ? const Color(0xFF2A2A35) : Colors.white,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: isDark ? Colors.white60 : Colors.black54,
                    size: 18,
                  ),
                  items: _countryCodes.map((c) {
                    final displayDial = c['dial']!.replaceAll('-CA', '');
                    return DropdownMenuItem<String>(
                      value: c['code'],
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(c['flag']!, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 6),
                          Text(
                            displayDial,
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5.sp,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      final selected = _countryCodes.firstWhere((c) => c['code'] == val);
                      onCodeChanged(selected['dial']!);
                    }
                  },
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: TextFormField(
                controller: controller,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                decoration: _buildInputDecoration('10-digit number', Icons.phone_rounded, isDark),
                validator: (v) => _validatePhone(v, isRequired: isRequired),
              ),
            ),
          ],
        ),
      ],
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
