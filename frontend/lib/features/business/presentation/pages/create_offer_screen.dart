import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/offer_model.dart';
import '../../data/repositories/offer_repository.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';

class CreateOfferScreen extends StatefulWidget {
  final String? offerId;
  const CreateOfferScreen({super.key, this.offerId});

  @override
  State<CreateOfferScreen> createState() => _CreateOfferScreenState();
}

class _CreateOfferScreenState extends State<CreateOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _discountController = TextEditingController();
  
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  String _selectedCategory = 'Food & Beverage';
  
  final List<String> _uploadedImages = [];
  bool _isUploading = false;
  
  final List<String> _categories = [
    'Food & Beverage',
    'Fashion & Apparel',
    'Fitness & Health',
    'Salon & Spa',
    'Automotive',
    'Retail Shop',
    'Entertainment',
  ];

  bool get isEditMode => widget.offerId != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final existingOffer = OfferRepository.instance.offersNotifier.value.firstWhere(
        (o) => o.id == widget.offerId,
        orElse: () => Offer(
          id: '',
          title: '',
          description: '',
          discountPercentage: 0,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          category: 'Food & Beverage',
          status: 'Draft',
          images: const [],
        ),
      );
      if (existingOffer.id.isNotEmpty) {
        _titleController.text = existingOffer.title;
        _descController.text = existingOffer.description;
        _discountController.text = existingOffer.discountPercentage.toInt().toString();
        _startDate = existingOffer.startDate;
        _endDate = existingOffer.endDate;
        if (_categories.contains(existingOffer.category)) {
          _selectedCategory = existingOffer.category;
        }
        _uploadedImages.addAll(existingOffer.images);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _simulateUpload() async {
    if (_uploadedImages.length >= 4) {
      AppSnackBar.show(
        context,
        message: 'Maximum 4 images allowed',
        type: SnackBarType.warning,
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    final mockImages = [
      'https://placehold.co/600x400/FF5733/FFFFFF/png?text=Offer+Image+1',
      'https://placehold.co/600x400/33FF57/FFFFFF/png?text=Offer+Image+2',
      'https://placehold.co/600x400/3357FF/FFFFFF/png?text=Offer+Image+3',
      'https://placehold.co/600x400/FACC15/000000/png?text=Offer+Image+4',
    ];

    setState(() {
      _uploadedImages.add(mockImages[_uploadedImages.length % mockImages.length]);
      _isUploading = false;
    });
  }

  void _removeImage(int index) {
    setState(() {
      _uploadedImages.removeAt(index);
    });
  }

  Offer _buildOfferFromForm(String status) {
    return Offer(
      id: isEditMode ? widget.offerId! : DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      discountPercentage: double.tryParse(_discountController.text.trim()) ?? 0.0,
      startDate: _startDate,
      endDate: _endDate,
      category: _selectedCategory,
      status: status,
      images: List.from(_uploadedImages.isEmpty ? ['https://placehold.co/600x400/8B5CF6/FFFFFF/png?text=Special+Offer'] : _uploadedImages),
    );
  }

  void _saveDraft() {
    if (_formKey.currentState!.validate()) {
      final draftOffer = _buildOfferFromForm('Draft');
      if (isEditMode) {
        OfferRepository.instance.updateOffer(draftOffer);
      } else {
        OfferRepository.instance.addOffer(draftOffer);
      }
      AppSnackBar.show(
        context,
        message: 'Offer saved as draft',
        type: SnackBarType.info,
      );
      context.pop();
    }
  }

  void _publish() {
    if (_formKey.currentState!.validate()) {
      final activeOffer = _buildOfferFromForm('Active');
      if (isEditMode) {
        OfferRepository.instance.updateOffer(activeOffer);
      } else {
        OfferRepository.instance.addOffer(activeOffer);
      }
      AppSnackBar.show(
        context,
        message: 'Offer published successfully!',
        type: SnackBarType.success,
      );
      context.pop();
    }
  }

  void _preview() {
    if (_formKey.currentState!.validate()) {
      final tempOffer = _buildOfferFromForm('Active');
      // Pass the offer model as an extra parameter
      context.push('/business/offer-preview', extra: tempOffer);
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.colorScheme.primary,
              onPrimary: theme.brightness == Brightness.dark ? Colors.black : Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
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
          isEditMode ? 'Edit Offer' : 'Create Offer',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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
                _buildLabel('Offer Title *', theme),
                TextFormField(
                  controller: _titleController,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                  decoration: _buildInputDecoration('e.g. Free Dessert with Coffee', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Offer title is required';
                    return null;
                  },
                ),
                SizedBox(height: 2.5.h),

                _buildLabel('Offer Description *', theme),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                  decoration: _buildInputDecoration('Write description & details of the promotion...', theme, isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Description is required';
                    return null;
                  },
                ),
                SizedBox(height: 2.5.h),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Discount % *', theme),
                          TextFormField(
                            controller: _discountController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('e.g. 50', theme, isDark),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Required';
                              final discount = double.tryParse(value);
                              if (discount == null || discount < 0 || discount > 100) return 'Invalid %';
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
                          _buildLabel('Category *', theme),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            style: TextStyle(fontSize: 15.sp, color: theme.colorScheme.onSurface),
                            decoration: _buildInputDecoration('Category', theme, isDark),
                            items: _categories.map((cat) {
                              return DropdownMenuItem(
                                value: cat,
                                child: Text(cat, style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 13.5.sp)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedCategory = val;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.5.h),

                // Date Fields
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Start Date', theme),
                          GestureDetector(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14.sp),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                                    style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                  ),
                                  Icon(Icons.calendar_month, size: 16.sp, color: theme.colorScheme.primary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('End Date', theme),
                          GestureDetector(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14.sp),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                                    style: TextStyle(fontSize: 14.5.sp, color: theme.colorScheme.onSurface),
                                  ),
                                  Icon(Icons.calendar_month, size: 16.sp, color: theme.colorScheme.primary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),

                // Upload Section
                _buildLabel('Media Upload (Simulated)', theme),
                GestureDetector(
                  onTap: _isUploading ? null : _simulateUpload,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16.sp),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.cloud_upload_outlined, color: theme.colorScheme.primary, size: 20.sp),
                        SizedBox(height: 1.h),
                        Text(
                          _isUploading ? 'Uploading mock asset...' : 'Tap to simulate photo upload',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5.sp),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_uploadedImages.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 3.w,
                      mainAxisSpacing: 3.w,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: _uploadedImages.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14.sp),
                              child: CachedNetworkImage(
                                imageUrl: _uploadedImages[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                child: const Icon(Icons.close, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
                SizedBox(height: 4.h),

                // Button row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saveDraft,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 1.8.h),
                          side: BorderSide(color: theme.colorScheme.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                        ),
                        child: Text(
                          'Save Draft',
                          style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 14.5.sp),
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _preview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0),
                          foregroundColor: isDark ? Colors.white : Colors.black87,
                          padding: EdgeInsets.symmetric(vertical: 1.8.h),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                        ),
                        child: Text(
                          'Preview',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5.sp),
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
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
                          onPressed: _publish,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: 1.8.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                          ),
                          child: Text(
                            isEditMode ? 'Save' : 'Publish',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5.sp),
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
          color: theme.colorScheme.onSurface,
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
