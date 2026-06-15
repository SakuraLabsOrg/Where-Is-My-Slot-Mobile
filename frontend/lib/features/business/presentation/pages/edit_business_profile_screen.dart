import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

class EditBusinessProfileScreen extends StatefulWidget {
  const EditBusinessProfileScreen({super.key});

  @override
  State<EditBusinessProfileScreen> createState() => _EditBusinessProfileScreenState();
}

class _EditBusinessProfileScreenState extends State<EditBusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _emailController;
  
  late ListedBusiness _originalBiz;

  @override
  void initState() {
    super.initState();
    final biz = BusinessRepository.instance.businessProfileNotifier.value;
    if (biz != null) {
      _originalBiz = biz;
    } else {
      _originalBiz = ListedBusiness(
        name: '',
        email: '',
        phone: '',
        category: 'Food & Beverage',
        description: '',
        address: '',
        city: '',
        state: '',
        pincode: '',
        parkingAvailable: false,
        amenities: [],
        images: [],
      );
    }

    _nameController = TextEditingController(text: _originalBiz.name);
    _descController = TextEditingController(text: _originalBiz.description);
    _phoneController = TextEditingController(text: _originalBiz.phone);
    _addressController = TextEditingController(text: _originalBiz.address);
    _emailController = TextEditingController(text: _originalBiz.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final updatedBiz = ListedBusiness(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        email: _emailController.text.trim(),
        category: _originalBiz.category,
        city: _originalBiz.city,
        state: _originalBiz.state,
        pincode: _originalBiz.pincode,
        parkingAvailable: _originalBiz.parkingAvailable,
        parkingSlots: _originalBiz.parkingSlots,
        valetParkingAvailable: _originalBiz.valetParkingAvailable,
        valetCapacity: _originalBiz.valetCapacity,
        amenities: _originalBiz.amenities,
        images: _originalBiz.images,
        status: _originalBiz.status,
      );

      // Re-save to notifier
      BusinessRepository.instance.setBusinessProfile(updatedBiz);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business profile updated successfully!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Edit Business Profile',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Business Name *', theme),
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onBackground),
                  decoration: _buildInputDecoration('e.g. The Grand Cafe', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Business name is required';
                    return null;
                  },
                ),
                SizedBox(height: 2.5.h),

                _buildLabel('Short Description *', theme),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onBackground),
                  decoration: _buildInputDecoration('What makes your business special?', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Description is required';
                    return null;
                  },
                ),
                SizedBox(height: 2.5.h),

                _buildLabel('Primary Contact Phone *', theme),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onBackground),
                  decoration: _buildInputDecoration('+91 98765 43210', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Phone is required';
                    return null;
                  },
                ),
                SizedBox(height: 2.5.h),

                _buildLabel('Business Email *', theme),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onBackground),
                  decoration: _buildInputDecoration('contact@business.com', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Email is required';
                    return null;
                  },
                ),
                SizedBox(height: 2.5.h),

                _buildLabel('Storefront Street Address *', theme),
                TextFormField(
                  controller: _addressController,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onBackground),
                  decoration: _buildInputDecoration('e.g. 12, MG Road', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Address is required';
                    return null;
                  },
                ),
                SizedBox(height: 4.h),

                // Save button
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
                      borderRadius: BorderRadius.circular(14.sp),
                    ),
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                      ),
                      child: Text(
                        'Save Changes',
                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.8.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5.sp,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onBackground,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, ThemeData theme, bool isDark) {
    final defaultBorderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13.5.sp, color: isDark ? Colors.grey[600] : Colors.grey[400]),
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
