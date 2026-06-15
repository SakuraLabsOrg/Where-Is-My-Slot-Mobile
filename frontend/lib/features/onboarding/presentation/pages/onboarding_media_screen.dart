import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/business_stepper.dart';
import '../bloc/onboarding_state_controller.dart';
import '../../data/repositories/business_repository.dart';

class OnboardingMediaScreen extends StatefulWidget {
  const OnboardingMediaScreen({super.key});

  @override
  State<OnboardingMediaScreen> createState() => _OnboardingMediaScreenState();
}

class _OnboardingMediaScreenState extends State<OnboardingMediaScreen> {
  final List<String> _uploadedImages = [];
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _uploadedImages.addAll(OnboardingStateController.instance.images);
  }

  // Simulates uploading an image
  void _simulateUpload() async {
    if (_uploadedImages.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 4 images allowed')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    final List<String> mockUrls = [
      'https://placehold.co/600x400/7C3AED/FFFFFF/png?text=Storefront+1',
      'https://placehold.co/600x400/22C55E/FFFFFF/png?text=Interior+2',
      'https://placehold.co/600x400/8B5CF6/FFFFFF/png?text=Products+3',
      'https://placehold.co/600x400/FACC15/000000/png?text=Menu+4',
    ];

    // Select url based on current count
    final url = mockUrls[_uploadedImages.length % mockUrls.length];

    // Simulate progress increments
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      setState(() {
        _uploadProgress = i * 0.1;
      });
    }

    setState(() {
      _uploadedImages.add(url);
      _isUploading = false;
      _uploadProgress = 0.0;
      OnboardingStateController.instance.images = List.from(_uploadedImages);
    });
  }

  void _removeImage(int index) {
    setState(() {
      _uploadedImages.removeAt(index);
      OnboardingStateController.instance.images = List.from(_uploadedImages);
    });
  }

  void _onSubmit() {
    if (_uploadedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload at least one image')),
      );
      return;
    }

    final state = OnboardingStateController.instance;

    // Create the listed business entity
    final newBusiness = ListedBusiness(
      name: state.name,
      email: state.email,
      phone: state.phone,
      category: state.category,
      description: state.description,
      address: state.address,
      city: state.city,
      state: state.state,
      pincode: state.pincode,
      parkingAvailable: state.parkingAvailable,
      parkingSlots: state.parkingSlots,
      valetParkingAvailable: state.valetParkingAvailable,
      valetCapacity: state.valetCapacity,
      amenities: List.from(state.amenities),
      images: List.from(state.images),
      status: 'Active', // Instantly active for MVP/testing purposes
    );

    // Save to the in-memory repository
    BusinessRepository.instance.setBusinessProfile(newBusiness);
    // Mark user account as having activated business tools
    BusinessRepository.instance.isBusinessAccountNotifier.value = true;

    // Show success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.sp)),
          title: const Text('Registration Submitted', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 16.w),
              SizedBox(height: 2.h),
              Text(
                'Your business "${newBusiness.name}" is pending approval. You can view its status in the profile tab.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // dismiss dialog
                  state.clear(); // clear state
                  
                  // Go back to profile screen
                  // In GoRouter structure, GoRouter.of(context).go('/profile')
                  context.go('/profile');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.brightness == Brightness.dark ? Colors.black : Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.sp),
                  ),
                ),
                child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onBack() {
    OnboardingStateController.instance.images = List.from(_uploadedImages);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Upload Media',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _onBack,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const BusinessStepper(currentStep: 4),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload Media',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Upload photos of your storefront, menu, products, or interior to attract more customers.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: theme.colorScheme.onBackground.withValues(alpha: 0.6),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    
                    // Main drop zone / upload trigger card
                    GestureDetector(
                      onTap: _isUploading ? null : _simulateUpload,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(20.sp),
                          border: Border.all(
                            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.all(3.w),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.cloud_upload_outlined,
                                color: theme.colorScheme.primary,
                                size: 22.sp,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Click to upload images',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              'Max 4 images • SVG, PNG, JPG, GIF (max. 5MB)',
                              style: TextStyle(
                                color: theme.colorScheme.onBackground.withValues(alpha: 0.5),
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: 2.5.h),
                            ElevatedButton(
                              onPressed: _isUploading ? null : _simulateUpload,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: isDark ? Colors.black : Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.sp),
                                ),
                              ),
                              child: const Text('Browse Files', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Simulated upload progress bar
                    if (_isUploading) ...[
                      SizedBox(height: 2.h),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Uploading file...',
                                style: TextStyle(fontSize: 13.sp, color: theme.colorScheme.primary),
                              ),
                              Text(
                                '${(_uploadProgress * 100).toInt()}%',
                                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4.sp),
                            child: LinearProgressIndicator(
                              value: _uploadProgress,
                              backgroundColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    SizedBox(height: 3.h),
                    
                    // Uploaded photos header
                    if (_uploadedImages.isNotEmpty) ...[
                      Text(
                        'Uploaded Photos (${_uploadedImages.length}/4)',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 15.sp),
                      ),
                      SizedBox(height: 1.5.h),
                      
                      // Preview Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 3.w,
                          mainAxisSpacing: 3.w,
                          childAspectRatio: 1.3,
                        ),
                        itemCount: _uploadedImages.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              // Cached image preview
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16.sp),
                                  child: CachedNetworkImage(
                                    imageUrl: _uploadedImages[index],
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
                                      child: const Center(child: CircularProgressIndicator()),
                                    ),
                                    errorWidget: (context, url, error) => const Icon(Icons.error),
                                  ),
                                ),
                              ),
                              // Remove Image button overlay
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: EdgeInsets.all(1.w),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                    
                    SizedBox(height: 5.h),
                    
                    // Bottom buttons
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
                        // Submit Button
                        Expanded(
                          child: SizedBox(
                            height: 6.h,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.green[600],
                                borderRadius: BorderRadius.circular(14.sp),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: _onSubmit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.sp),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Submit',
                                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(width: 1.5.w),
                                    Icon(Icons.check, size: 14.sp),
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
