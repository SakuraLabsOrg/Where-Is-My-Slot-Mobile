import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/di/dependency_injection.dart';
import '../../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../../onboarding/data/repositories/business_repository.dart';
import '../../../domain/repositories/business_repository.dart';
import '../../bloc/business_bloc.dart';
import '../../bloc/business_event.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessReviewStep extends StatefulWidget {
  final VoidCallback onBack;

  const BusinessReviewStep({super.key, required this.onBack});

  @override
  State<BusinessReviewStep> createState() => _BusinessReviewStepState();
}

class _BusinessReviewStepState extends State<BusinessReviewStep> {
  bool _acceptedTerms = false;
  bool _isSubmitting = false;

  Future<void> _submitBusiness() async {
    if (!_acceptedTerms) return;

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      context.push('/auth/email?redirect=/onboarding/basics');
      return;
    }

    setState(() => _isSubmitting = true);
    final wizardState = context.read<BusinessWizardBloc>().state;

    final newBusiness = ListedBusiness(
      name: wizardState.name,
      tagline: wizardState.tagline,
      category: wizardState.category,
      description: wizardState.description,
      establishedYear: int.tryParse(wizardState.establishedYear),
      phone: wizardState.phone,
      whatsappNumber: wizardState.whatsapp,
      email: wizardState.email,
      websiteUrl: wizardState.website,
      contactPerson: wizardState.contactPerson,
      gstNumber: wizardState.gst,
      address: wizardState.address,
      country: wizardState.country,
      city: wizardState.city,
      state: wizardState.stateName,
      landmark: wizardState.landmark,
      area: wizardState.area,
      pincode: wizardState.pincode,
      latitude: wizardState.latitude,
      longitude: wizardState.longitude,
      parkingAvailable: wizardState.providesParking && wizardState.parkingSlots > 0,
      parkingSlots: wizardState.providesParking ? wizardState.parkingSlots : 0,
      valetParkingAvailable: wizardState.valetAvailable,
      valetCapacity: wizardState.valetCapacity,
      amenities: List.from(wizardState.amenities),
      paymentModes: List.from(wizardState.paymentMethods),
      petPolicy: wizardState.petPolicy,
      seating: List.from(wizardState.seating),
      logo: wizardState.logoUrl,
      coverPhoto: wizardState.coverPhotoUrl,
      images: List.from(wizardState.images),
      businessRegistrationProof: wizardState.registrationProofUrl,
      ownerIdProof: wizardState.ownerIdProofUrl,
      timings: {
        'open': wizardState.openTime,
        'close': wizardState.closeTime,
      },
      status: 'PENDING',
    );

    final result = await getIt<BusinessRepository>().onboardBusiness(newBusiness, 'Partner@123');
    if (mounted) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      setState(() => _isSubmitting = false);
      if (result.isSuccess) {
        context.read<BusinessBloc>().add(BusinessLoadRequested());
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Dialog(
            backgroundColor: isDark ? const Color(0xFF1E1E26) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: AppColors.accentYellow.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 48),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Submission Received!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 1.2.h),
                  Text(
                    'Your business listing has been submitted for review. You can track your approval status on your profile tab.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.45,
                      color: isDark ? const Color(0xFFCBD5E1) : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 2.5.h),
                  SizedBox(
                    width: double.infinity,
                    height: 5.2.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.go('/profile');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentYellow,
                        foregroundColor: AppColors.primaryText,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        'Return to Profile',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        final err = result.error;
        final isTokenExpired = err?.statusCode == 401 ||
            (err?.message.toLowerCase().contains('token') ?? false) ||
            (err?.message.toLowerCase().contains('expired') ?? false);
        if (isTokenExpired) {
          final refreshed = await _showSessionExpiredReauthDialog(
            context,
            prefillEmail: authState.user.account.email.isNotEmpty
                ? authState.user.account.email
                : wizardState.email,
            isDark: isDark,
          );
          if (refreshed && mounted) {
            await _submitBusiness();
          }
          return;
        }
        AppSnackBar.show(
          context,
          message: err?.message ?? 'Submission failed. Please verify information.',
          type: SnackBarType.error,
        );
      }
    }
  }

  Future<bool> _showSessionExpiredReauthDialog(
    BuildContext context, {
    required String prefillEmail,
    required bool isDark,
  }) async {
    final emailCtrl = TextEditingController(text: prefillEmail);
    final passwordCtrl = TextEditingController();
    String? errorMsg;
    bool isLoggingIn = false;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E26) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Session Expired',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.primaryText,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your login session expired while completing the form. Sign in again to submit without losing your details.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              if (errorMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorMsg!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoggingIn ? null : () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoggingIn
                  ? null
                  : () async {
                      final email = emailCtrl.text.trim();
                      final password = passwordCtrl.text;
                      if (email.isEmpty || password.isEmpty) {
                        setDialogState(() => errorMsg = 'Enter email and password.');
                        return;
                      }
                      setDialogState(() {
                        isLoggingIn = true;
                        errorMsg = null;
                      });
                      final authRepo = getIt<AuthRepository>();
                      var loginRes = await authRepo.businessLogin(
                        email: email,
                        password: password,
                      );
                      if (!loginRes.isSuccess) {
                        loginRes = await authRepo.login(
                          email: email,
                          password: password,
                        );
                      }
                      if (!ctx.mounted) return;
                      if (loginRes.isSuccess) {
                        Navigator.of(ctx).pop(true);
                      } else {
                        setDialogState(() {
                          isLoggingIn = false;
                          errorMsg = loginRes.error?.message ?? 'Invalid credentials.';
                        });
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentYellow,
                foregroundColor: AppColors.primaryText,
              ),
              child: isLoggingIn
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Sign In & Submit'),
            ),
          ],
        ),
      ),
    );
    emailCtrl.dispose();
    passwordCtrl.dispose();
    return result ?? false;
  }

  void _showTermsModal(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: 82.h,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1B1B22) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag indicator & Title
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white38 : Colors.black26,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  const Icon(Icons.gavel_rounded, color: AppColors.accentYellow, size: 26),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      'Business Partner Terms & Conditions',
                      style: TextStyle(
                        fontSize: 16.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, thickness: 1.2),

              // Scrollable Clauses with Large, High-Contrast Typography
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTermSection(
                        '1. Accuracy of Business Information',
                        'Partner agrees to provide true, accurate, and up-to-date information regarding store location, operating hours, parking slot inventory, and valet availability. Misrepresentation may result in listing suspension.',
                        isDark,
                      ),
                      _buildTermSection(
                        '2. Real-Time Booking & Slot Honor',
                        'Partner agrees to honor all customer slot reservations and parking allocations submitted via NearSpot in real-time according to listed timings and rates.',
                        isDark,
                      ),
                      _buildTermSection(
                        '3. Administrative Verification & Approval SLA',
                        'All merchant listings are subject to administrative review. Listing activation occurs upon successful verification of uploaded GST/Business Registration proofs.',
                        isDark,
                      ),
                      _buildTermSection(
                        '4. Platform Standards & Customer Safety',
                        'Partner agrees to maintain clean, safe, and accessible facilities for customers. Any fraudulent activity or verified customer safety violation will lead to immediate account termination.',
                        isDark,
                      ),
                      _buildTermSection(
                        '5. Data Confidentiality & Privacy',
                        'Customer personal data and booking history accessible through the partner dashboard must be treated as strictly confidential and used solely for service fulfillment.',
                        isDark,
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 2.h),
              SizedBox(
                width: double.infinity,
                height: 5.6.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() => _acceptedTerms = true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentYellow,
                    foregroundColor: AppColors.primaryText,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    'I Understand & Accept Terms',
                    style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTermSection(String title, String body, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.5,
              color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget(String pathOrUrl, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Image.network(
        pathOrUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _buildFallbackImageContainer(width, height),
      );
    } else if (pathOrUrl.isNotEmpty && File(pathOrUrl).existsSync()) {
      return Image.file(
        File(pathOrUrl),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _buildFallbackImageContainer(width, height),
      );
    }
    return _buildFallbackImageContainer(width, height);
  }

  Widget _buildFallbackImageContainer(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF2A2A35),
      child: const Icon(Icons.storefront_rounded, color: AppColors.accentYellow, size: 28),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = context.watch<BusinessWizardBloc>().state;

    final primaryTextColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? const Color(0xFFCBD5E1) : Colors.black54;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            children: [
              // Section Title Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accentYellow.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.verified_rounded, color: AppColors.accentYellow, size: 24),
                  ),
                  SizedBox(width: 3.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step 5: Final Review',
                        style: TextStyle(
                          fontSize: 17.5.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                      Text(
                        'Verify your business preview & submit listing',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 2.5.h),

              // Hero Preview Card (Live Storefront Mockup)
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.accentYellow.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                          child: SizedBox(
                            height: 16.h,
                            width: double.infinity,
                            child: _buildImageWidget(state.coverPhotoUrl),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              state.category,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accentYellow,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -24,
                          left: 16,
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: isDark ? const Color(0xFF1E1E26) : Colors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
                              ],
                            ),
                            child: ClipOval(
                              child: _buildImageWidget(state.logoUrl, width: 64, height: 64),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.5.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  state.name.isEmpty ? 'Your Business Name' : state.name,
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: primaryTextColor,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.schedule_rounded, size: 14, color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Pending Approval',
                                      style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: Colors.amber[700]),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (state.tagline.isNotEmpty) ...[
                            SizedBox(height: 0.4.h),
                            Text(
                              state.tagline,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontStyle: FontStyle.italic,
                                color: secondaryTextColor,
                              ),
                            ),
                          ],
                          if (state.description.isNotEmpty) ...[
                            SizedBox(height: 1.h),
                            Text(
                              state.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: primaryTextColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),

              // Contact Card
              _buildSectionCard(
                isDark: isDark,
                icon: Icons.storefront_rounded,
                title: 'Business Information',
                primaryTextColor: primaryTextColor,
                secondaryTextColor: secondaryTextColor,
                child: Column(
                  children: [
                    _buildRowItem('Contact Person', state.contactPerson.isEmpty ? 'N/A' : state.contactPerson, primaryTextColor, secondaryTextColor),
                    _buildRowItem('Phone Number', state.phone, primaryTextColor, secondaryTextColor),
                    _buildRowItem('WhatsApp', state.whatsapp.isEmpty ? 'N/A' : state.whatsapp, primaryTextColor, secondaryTextColor),
                    _buildRowItem('Email Address', state.email, primaryTextColor, secondaryTextColor),
                    if (state.website.isNotEmpty)
                      _buildRowItem('Website', state.website, primaryTextColor, secondaryTextColor),
                    if (state.establishedYear.isNotEmpty)
                      _buildRowItem('Est. Year', state.establishedYear, primaryTextColor, secondaryTextColor),
                    if (state.gst.isNotEmpty)
                      _buildRowItem('GSTIN / Tax ID', state.gst, primaryTextColor, secondaryTextColor),
                  ],
                ),
              ),
              SizedBox(height: 2.h),

              // Location Card
              _buildSectionCard(
                isDark: isDark,
                icon: Icons.location_on_rounded,
                title: 'Store Location',
                primaryTextColor: primaryTextColor,
                secondaryTextColor: secondaryTextColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRowItem('Street Address', state.address, primaryTextColor, secondaryTextColor),
                    _buildRowItem('City & State', '${state.city}, ${state.stateName}', primaryTextColor, secondaryTextColor),
                    _buildRowItem('Country & Pincode', '${state.country} - ${state.pincode}', primaryTextColor, secondaryTextColor),
                    _buildRowItem('Map Coordinates', '${state.latitude.toStringAsFixed(4)}, ${state.longitude.toStringAsFixed(4)}', primaryTextColor, secondaryTextColor),
                  ],
                ),
              ),
              SizedBox(height: 2.h),

              // Hours Card
              _buildSectionCard(
                isDark: isDark,
                icon: Icons.tune_rounded,
                title: 'Hours & Facilities',
                primaryTextColor: primaryTextColor,
                secondaryTextColor: secondaryTextColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRowItem('Operating Hours', '${state.openTime} - ${state.closeTime}', primaryTextColor, secondaryTextColor),
                    _buildRowItem('Car Parking Slots', '${state.parkingSlots} Slots', primaryTextColor, secondaryTextColor),
                    _buildRowItem('Valet Service', state.valetAvailable ? 'Available (${state.valetCapacity} Capacity)' : 'Not Available', primaryTextColor, secondaryTextColor),
                    _buildRowItem('Pet Policy', state.petPolicy, primaryTextColor, secondaryTextColor),
                    SizedBox(height: 1.5.h),

                    Text('Payment Modes', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: secondaryTextColor)),
                    SizedBox(height: 0.8.h),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: state.paymentMethods
                          .map((m) => _buildBadgeChip(m, AppColors.accentYellow.withValues(alpha: 0.2), primaryTextColor))
                          .toList(),
                    ),
                    SizedBox(height: 1.5.h),

                    Text('Amenities', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: secondaryTextColor)),
                    SizedBox(height: 0.8.h),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: state.amenities
                          .map((a) => _buildBadgeChip(a, isDark ? const Color(0xFF262630) : const Color(0xFFE2E8F0), primaryTextColor))
                          .toList(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),

              // Media Card
              _buildSectionCard(
                isDark: isDark,
                icon: Icons.photo_library_rounded,
                title: 'Media & Verification Documents',
                primaryTextColor: primaryTextColor,
                secondaryTextColor: secondaryTextColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Storefront Gallery (${state.images.length})', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: secondaryTextColor)),
                    SizedBox(height: 1.h),
                    if (state.images.isNotEmpty)
                      SizedBox(
                        height: 9.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.images.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 9.h,
                                height: 9.h,
                                child: _buildImageWidget(state.images[index]),
                              ),
                            );
                          },
                        ),
                      )
                    else
                      Text('No gallery photos added', style: TextStyle(fontSize: 12.5.sp, color: secondaryTextColor)),

                    SizedBox(height: 1.5.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDocStatusTile(
                            title: 'Registration Proof',
                            isUploaded: state.registrationProofUrl.isNotEmpty,
                            isDark: isDark,
                            primaryTextColor: primaryTextColor,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: _buildDocStatusTile(
                            title: 'Owner ID Proof',
                            isUploaded: state.ownerIdProofUrl.isNotEmpty,
                            isDark: isDark,
                            primaryTextColor: primaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // Interactive Terms Acceptance Checkbox Card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      activeColor: AppColors.accentYellow,
                      checkColor: AppColors.primaryText,
                      onChanged: (val) => setState(() => _acceptedTerms = val ?? false),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showTermsModal(context, isDark),
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              color: primaryTextColor,
                            ),
                            children: [
                              const TextSpan(text: 'I confirm my details and agree to the '),
                              TextSpan(
                                text: 'Business Partner Terms & Conditions',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accentYellow,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.accentYellow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Action Buttons
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 5.2.h,
                  child: OutlinedButton(
                    onPressed: _isSubmitting ? null : widget.onBack,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
                      foregroundColor: primaryTextColor,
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
                    onPressed: (_acceptedTerms && !_isSubmitting) ? _submitBusiness : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentYellow,
                      foregroundColor: AppColors.primaryText,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.primaryText),
                          )
                        : const Text('Submit Listing', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required IconData icon,
    required String title,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accentYellow, size: 22),
              SizedBox(width: 2.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: primaryTextColor,
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          child,
        ],
      ),
    );
  }

  Widget _buildRowItem(String label, String value, Color primaryTextColor, Color secondaryTextColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5.sp,
              color: secondaryTextColor,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: primaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeChip(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: textColor),
      ),
    );
  }

  Widget _buildDocStatusTile({
    required String title,
    required bool isUploaded,
    required bool isDark,
    required Color primaryTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUploaded ? Colors.green : (isDark ? AppColors.darkBorder : AppColors.border),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isUploaded ? Icons.check_circle_rounded : Icons.pending_outlined,
            size: 18,
            color: isUploaded ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: primaryTextColor),
            ),
          ),
        ],
      ),
    );
  }
}
