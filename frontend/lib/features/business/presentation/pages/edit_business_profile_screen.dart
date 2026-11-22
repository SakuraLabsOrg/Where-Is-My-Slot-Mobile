import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../bloc/business_bloc.dart';
import '../bloc/business_event.dart';
import '../bloc/business_state.dart';

class EditBusinessProfileScreen extends StatefulWidget {
  const EditBusinessProfileScreen({super.key});

  @override
  State<EditBusinessProfileScreen> createState() => _EditBusinessProfileScreenState();
}

class _EditBusinessProfileScreenState extends State<EditBusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late ListedBusiness _originalBiz;
  bool _isSaving = false;

  // Controllers - Basic Info
  late final TextEditingController _nameController;
  late final TextEditingController _taglineController;
  late final TextEditingController _descController;
  late final TextEditingController _estYearController;
  late final TextEditingController _gstController;
  late final TextEditingController _contactPersonController;

  // Controllers - Contact Details
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _websiteController;

  // Controllers - Location Details
  late final TextEditingController _addressController;
  late final TextEditingController _plotController;
  late final TextEditingController _buildingController;
  late final TextEditingController _streetController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _areaController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _mapsUrlController;

  @override
  void initState() {
    super.initState();
    final bizBloc = getIt<BusinessBloc>();
    final biz = bizBloc.state.activeBusiness ??
        (bizBloc.state.ownedBusinesses.isNotEmpty ? bizBloc.state.ownedBusinesses.first : null);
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
      bizBloc.add(BusinessLoadRequested());
    }

    // Basic Info Controllers
    _nameController = TextEditingController(text: _originalBiz.name);
    _taglineController = TextEditingController(text: _originalBiz.tagline ?? '');
    _descController = TextEditingController(text: _originalBiz.description);
    _estYearController = TextEditingController(
      text: _originalBiz.establishedYear != null ? _originalBiz.establishedYear.toString() : '',
    );
    _gstController = TextEditingController(text: _originalBiz.gstNumber ?? '');
    _contactPersonController = TextEditingController(text: _originalBiz.contactPerson ?? '');

    // Contact Controllers
    _phoneController = TextEditingController(text: _originalBiz.phone);
    _emailController = TextEditingController(text: _originalBiz.email);
    _whatsappController = TextEditingController(text: _originalBiz.whatsappNumber ?? '');
    _websiteController = TextEditingController(text: _originalBiz.websiteUrl ?? '');

    // Location Controllers
    _addressController = TextEditingController(text: _originalBiz.address);
    _plotController = TextEditingController(text: _originalBiz.plotNo ?? '');
    _buildingController = TextEditingController(text: _originalBiz.buildingName ?? '');
    _streetController = TextEditingController(text: _originalBiz.streetName ?? '');
    _landmarkController = TextEditingController(text: _originalBiz.landmark ?? '');
    _areaController = TextEditingController(text: _originalBiz.area ?? '');
    _cityController = TextEditingController(text: _originalBiz.city);
    _stateController = TextEditingController(text: _originalBiz.state);
    _pincodeController = TextEditingController(text: _originalBiz.pincode);
    _mapsUrlController = TextEditingController(text: _originalBiz.googleMapsUrl ?? '');
  }

  void _populateControllers(ListedBusiness biz) {
    _originalBiz = biz;
    _nameController.text = biz.name;
    _taglineController.text = biz.tagline ?? '';
    _descController.text = biz.description;
    _estYearController.text = biz.establishedYear != null ? biz.establishedYear.toString() : '';
    _gstController.text = biz.gstNumber ?? '';
    _contactPersonController.text = biz.contactPerson ?? '';
    _phoneController.text = biz.phone;
    _emailController.text = biz.email;
    _whatsappController.text = biz.whatsappNumber ?? '';
    _websiteController.text = biz.websiteUrl ?? '';
    _addressController.text = biz.address;
    _plotController.text = biz.plotNo ?? '';
    _buildingController.text = biz.buildingName ?? '';
    _streetController.text = biz.streetName ?? '';
    _landmarkController.text = biz.landmark ?? '';
    _areaController.text = biz.area ?? '';
    _cityController.text = biz.city;
    _stateController.text = biz.state;
    _pincodeController.text = biz.pincode;
    _mapsUrlController.text = biz.googleMapsUrl ?? '';
  }

  @override
  void dispose() {
    // Basic Info
    _nameController.dispose();
    _taglineController.dispose();
    _descController.dispose();
    _estYearController.dispose();
    _gstController.dispose();
    _contactPersonController.dispose();

    // Contact
    _phoneController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _websiteController.dispose();

    // Location
    _addressController.dispose();
    _plotController.dispose();
    _buildingController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _mapsUrlController.dispose();

    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final updatedBiz = _originalBiz.copyWith(
        name: _nameController.text.trim(),
        tagline: _taglineController.text.trim().isEmpty ? null : _taglineController.text.trim(),
        description: _descController.text.trim(),
        establishedYear: int.tryParse(_estYearController.text.trim()),
        gstNumber: _gstController.text.trim().isEmpty ? null : _gstController.text.trim(),
        contactPerson: _contactPersonController.text.trim().isEmpty ? null : _contactPersonController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        whatsappNumber: _whatsappController.text.trim().isEmpty ? null : _whatsappController.text.trim(),
        websiteUrl: _websiteController.text.trim().isEmpty ? null : _websiteController.text.trim(),
        address: _addressController.text.trim(),
        plotNo: _plotController.text.trim().isEmpty ? null : _plotController.text.trim(),
        buildingName: _buildingController.text.trim().isEmpty ? null : _buildingController.text.trim(),
        streetName: _streetController.text.trim().isEmpty ? null : _streetController.text.trim(),
        landmark: _landmarkController.text.trim().isEmpty ? null : _landmarkController.text.trim(),
        area: _areaController.text.trim().isEmpty ? null : _areaController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
        googleMapsUrl: _mapsUrlController.text.trim().isEmpty ? null : _mapsUrlController.text.trim(),
      );

      // Dispatch event to Global BusinessBloc
      _isSaving = true;
      getIt<BusinessBloc>().add(BusinessUpdateRequested(updatedBiz));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<BusinessBloc, BusinessState>(
      bloc: getIt<BusinessBloc>(),
      listener: (context, state) {
        if (_isSaving && state.status == BusinessStatus.success) {
          _isSaving = false;
          AppSnackBar.show(
            context,
            message: 'Business profile updated successfully!',
            type: SnackBarType.success,
          );
          context.pop();
        } else if (!_isSaving && state.status == BusinessStatus.success) {
          final loadedBiz = state.activeBusiness ??
              (state.ownedBusinesses.isNotEmpty ? state.ownedBusinesses.first : null);
          if (loadedBiz != null) {
            _populateControllers(loadedBiz);
          }
        } else if (state.status == BusinessStatus.failure) {
          final wasSaving = _isSaving;
          _isSaving = false;
          AppSnackBar.show(
            context,
            message: state.errorMessage ??
                (wasSaving ? 'Failed to update business profile' : 'Failed to load business profile'),
            type: SnackBarType.error,
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == BusinessStatus.loading;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Edit Business Profile',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
            ),
            centerTitle: true,
            leading: const AppBackButton(),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Basic Info
                    _buildSectionHeader('Basic Details', Icons.storefront_rounded, theme),
                    _buildCardWrapper(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Business Name *', theme),
                          TextFormField(
                            controller: _nameController,
                            enabled: !isLoading,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('e.g. The Grand Cafe', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Business name is required';
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Business Tagline', theme),
                          TextFormField(
                            controller: _taglineController,
                            enabled: !isLoading,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('e.g. Finest Coffee & Desserts', theme, isDark),
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Description *', theme),
                          TextFormField(
                            controller: _descController,
                            enabled: !isLoading,
                            maxLines: 3,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('What makes your business special?', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Description is required';
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Est. Year', theme),
                                    TextFormField(
                                      controller: _estYearController,
                                      enabled: !isLoading,
                                      keyboardType: TextInputType.number,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. 2018', theme, isDark),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('GSTIN Number', theme),
                                    TextFormField(
                                      controller: _gstController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. 22AAAAA0000A1Z5', theme, isDark),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Contact Person Name', theme),
                          TextFormField(
                            controller: _contactPersonController,
                            enabled: !isLoading,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('e.g. John Doe', theme, isDark),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Section 2: Contact Details
                    _buildSectionHeader('Contact Information', Icons.contact_mail_rounded, theme),
                    _buildCardWrapper(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Business Email *', theme),
                          TextFormField(
                            controller: _emailController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('contact@business.com', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Email is required';
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Primary Contact Phone *', theme),
                          TextFormField(
                            controller: _phoneController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.phone,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('+91 98765 43210', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Phone number is required';
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('WhatsApp Number', theme),
                          TextFormField(
                            controller: _whatsappController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.phone,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('WhatsApp number', theme, isDark),
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Website Link', theme),
                          TextFormField(
                            controller: _websiteController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.url,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('https://yoursite.com', theme, isDark),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Section 3: Location Details
                    _buildSectionHeader('Location & Address', Icons.location_on_rounded, theme),
                    _buildCardWrapper(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Street Address *', theme),
                          TextFormField(
                            controller: _addressController,
                            enabled: !isLoading,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('e.g. 12, Main Road', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Street address is required';
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Plot No.', theme),
                                    TextFormField(
                                      controller: _plotController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. GF-2', theme, isDark),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Building Name', theme),
                                    TextFormField(
                                      controller: _buildingController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. Unity Mall', theme, isDark),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Landmark', theme),
                                    TextFormField(
                                      controller: _landmarkController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. Near Metro Station', theme, isDark),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Area / Locality', theme),
                                    TextFormField(
                                      controller: _areaController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. Kaloor', theme, isDark),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('City *', theme),
                                    TextFormField(
                                      controller: _cityController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. Kochi', theme, isDark),
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) return 'City is required';
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('State *', theme),
                                    TextFormField(
                                      controller: _stateController,
                                      enabled: !isLoading,
                                      style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                      decoration: _buildInputDecoration('e.g. Kerala', theme, isDark),
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) return 'State is required';
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Pincode *', theme),
                          TextFormField(
                            controller: _pincodeController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.number,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('e.g. 682017', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Pincode is required';
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          _buildLabel('Google Maps URL', theme),
                          TextFormField(
                            controller: _mapsUrlController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.url,
                            style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('https://maps.google.com/?q=...', theme, isDark),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4.h),

                    // Submit Button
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
                          onPressed: isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                          ),
                          child: isLoading
                              ? SizedBox(
                                  height: 3.h,
                                  width: 3.h,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                  ),
                                )
                              : Text(
                                  'Save Changes',
                                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, letterSpacing: 0.5),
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
      },
    );
  }

  Widget _buildSectionHeader(String text, IconData icon, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h),
      child: Row(
        children: [
          Icon(icon, size: 17.sp, color: theme.colorScheme.primary),
          SizedBox(width: 2.w),
          Text(
            text,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 14.5.sp,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardWrapper({required Widget child, required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: child,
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
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, ThemeData theme, bool isDark) {
    final defaultBorderColor = isDark ? const Color(0xFF2E2E2E) : const Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13.5.sp, color: isDark ? Colors.grey[600] : Colors.grey[400]),
      filled: true,
      fillColor: isDark ? const Color(0xFF161616) : const Color(0xFFF8FAFC),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.sp),
        borderSide: BorderSide(color: defaultBorderColor, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.sp),
        borderSide: BorderSide(color: defaultBorderColor, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.sp),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2.0),
      ),
    );
  }
}
