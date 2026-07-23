import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/di/dependency_injection.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/datasources/business_remote_datasource.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessUploadsStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const BusinessUploadsStep({super.key, required this.onNext, required this.onBack});

  @override
  State<BusinessUploadsStep> createState() => _BusinessUploadsStepState();
}

class _BusinessUploadsStepState extends State<BusinessUploadsStep> {
  final ImagePicker _picker = ImagePicker();
  final List<String> _uploadedUrls = [];
  String _logoUrl = '';
  String _coverPhotoUrl = '';
  String _registrationProofUrl = '';
  String _ownerIdProofUrl = '';

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;
    _uploadedUrls.addAll(state.images);
    _logoUrl = state.logoUrl;
    _coverPhotoUrl = state.coverPhotoUrl;
    _registrationProofUrl = state.registrationProofUrl;
    _ownerIdProofUrl = state.ownerIdProofUrl;
  }

  Future<void> _pickGalleryImages() async {
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (files.isEmpty) return;
      setState(() {
        _uploadedUrls.addAll(files.map((f) => f.path));
      });
    } catch (_) {}
  }

  Future<void> _pickLogo() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _logoUrl = file.path);
    }
  }

  Future<void> _pickCover() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _coverPhotoUrl = file.path);
    }
  }

  Future<void> _pickRegProof() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _registrationProofUrl = file.path);
    }
  }

  Future<void> _pickIdProof() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _ownerIdProofUrl = file.path);
    }
  }

  Future<String> _uploadSinglePathIfNeeded(String pathOrUrl) async {
    if (pathOrUrl.isEmpty) return '';
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl; // Already uploaded Cloudinary URL
    }
    // Local file path — upload to Cloudinary upon clicking Next
    try {
      final file = File(pathOrUrl);
      if (!await file.exists()) return '';
      final result = await getIt<BusinessRemoteDataSource>().uploadImage(file);
      if (result.isSuccess) {
        final resMap = result.dataOrThrow;
        final innerData = resMap['data'] is Map<String, dynamic>
            ? resMap['data'] as Map<String, dynamic>
            : resMap;
        final url = (innerData['url'] ??
                innerData['imageUrl'] ??
                innerData['secure_url'] ??
                resMap['url'] ??
                '')
            .toString();
        if (url.isNotEmpty) return url;
      }
    } catch (_) {}
    return pathOrUrl;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final uploadedLogo = await _uploadSinglePathIfNeeded(_logoUrl);
      final uploadedCover = await _uploadSinglePathIfNeeded(_coverPhotoUrl);
      final uploadedReg = await _uploadSinglePathIfNeeded(_registrationProofUrl);
      final uploadedId = await _uploadSinglePathIfNeeded(_ownerIdProofUrl);

      final List<String> finalGalleryUrls = [];
      for (final path in _uploadedUrls) {
        final url = await _uploadSinglePathIfNeeded(path);
        if (url.isNotEmpty) finalGalleryUrls.add(url);
      }

      if (mounted) {
        context.read<BusinessWizardBloc>().add(
              BusinessWizardUploadsUpdated(
                images: finalGalleryUrls,
                logoUrl: uploadedLogo,
                coverPhotoUrl: uploadedCover,
                registrationProofUrl: uploadedReg,
                ownerIdProofUrl: uploadedId,
              ),
            );
        widget.onNext();
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildPreviewImage(String pathOrUrl) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Image.network(
        pathOrUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image_rounded, color: AppColors.accentYellow, size: 28),
        ),
      );
    } else {
      return Image.file(
        File(pathOrUrl),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image_rounded, color: AppColors.accentYellow, size: 28),
        ),
      );
    }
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
                    child: const Icon(Icons.verified_user_rounded, color: AppColors.accentYellow, size: 24),
                  ),
                  SizedBox(width: 3.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step 4: Photos & Verification',
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                      Text(
                        'Upload logo, storefront photos & legal ID proofs',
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

              // Logo & Cover Section Card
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
                      'Branding (Logo & Cover)',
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
                          child: _buildUploadTile(
                            title: 'Store Logo',
                            url: _logoUrl,
                            icon: Icons.storefront_rounded,
                            onTap: _pickLogo,
                            onRemove: () => setState(() => _logoUrl = ''),
                            isDark: isDark,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: _buildUploadTile(
                            title: 'Cover Photo',
                            url: _coverPhotoUrl,
                            icon: Icons.panorama_rounded,
                            onTap: _pickCover,
                            onRemove: () => setState(() => _coverPhotoUrl = ''),
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // Compact Storefront Gallery Photos Card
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Storefront Gallery (${_uploadedUrls.length})',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                ),
                              ),
                              Text(
                                'Store photos attract 3x more customers',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _pickGalleryImages,
                          icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                          label: Text(
                            'Add Photos',
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentYellow,
                            foregroundColor: AppColors.primaryText,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    // Inline Grid of Photos with Add Tile
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: _uploadedUrls.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // Interactive "Add Photos" Tile
                          return InkWell(
                            onTap: _isSubmitting ? null : _pickGalleryImages,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentYellow.withValues(alpha: 0.6),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_photo_alternate_rounded, color: AppColors.accentYellow, size: 26),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add Photo',
                                    style: TextStyle(
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final photoIndex = index - 1;
                        final photoUrl = _uploadedUrls[photoIndex];

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _buildPreviewImage(photoUrl),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => setState(() => _uploadedUrls.removeAt(photoIndex)),
                                child: const CircleAvatar(
                                  radius: 11,
                                  backgroundColor: Colors.black87,
                                  child: Icon(Icons.close_rounded, size: 13, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // Verification Documents Card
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
                      'Legal & ID Proof Documents (Optional)',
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
                          child: _buildUploadTile(
                            title: 'Registration Proof',
                            url: _registrationProofUrl,
                            icon: Icons.receipt_long_rounded,
                            onTap: _pickRegProof,
                            onRemove: () => setState(() => _registrationProofUrl = ''),
                            isDark: isDark,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: _buildUploadTile(
                            title: 'Owner ID Proof',
                            url: _ownerIdProofUrl,
                            icon: Icons.badge_rounded,
                            onTap: _pickIdProof,
                            onRemove: () => setState(() => _ownerIdProofUrl = ''),
                            isDark: isDark,
                          ),
                        ),
                      ],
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
                    onPressed: _isSubmitting ? null : _submit,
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
                        : const Text('Next: Final Review', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadTile({
    required String title,
    required String url,
    required IconData icon,
    required VoidCallback onTap,
    required VoidCallback onRemove,
    required bool isDark,
  }) {
    return InkWell(
      onTap: _isSubmitting ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 14.h,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: url.isNotEmpty ? AppColors.accentYellow : (isDark ? AppColors.darkBorder : AppColors.border),
            width: url.isNotEmpty ? 1.8 : 1.2,
          ),
        ),
        child: url.isNotEmpty
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _buildPreviewImage(url),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: onRemove,
                      child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.black87,
                        child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: AppColors.accentYellow, size: 24),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
