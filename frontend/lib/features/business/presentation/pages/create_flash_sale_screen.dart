import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_event.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/network/network_result.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../flash_sales/data/datasources/flash_deals_remote_datasource.dart';

class CreateFlashSaleScreen extends StatefulWidget {
  const CreateFlashSaleScreen({super.key});

  @override
  State<CreateFlashSaleScreen> createState() => _CreateFlashSaleScreenState();
}

class _CreateFlashSaleScreenState extends State<CreateFlashSaleScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _discountController = TextEditingController();
  final _quantityController = TextEditingController();

  int _durationHours = 2;
  bool _isPublishing = false;
  double? _computedOfferPrice;

  late AnimationController _flashController;
  late Animation<double> _flashAnimation;

  final List<String> _categories = [
    'Food & Dining', 'Fashion', 'Electronics', 'Beauty', 'Fitness', 'Travel', 'Other'
  ];
  String _selectedCategory = 'Food & Dining';

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _flashAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _flashController, curve: Curves.easeInOut),
    );
    _originalPriceController.addListener(_recalculate);
    _discountController.addListener(_recalculate);
  }

  @override
  void dispose() {
    _flashController.dispose();
    _productNameController.dispose();
    _descriptionController.dispose();
    _originalPriceController.dispose();
    _discountController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _recalculate() {
    final orig = double.tryParse(_originalPriceController.text);
    final disc = double.tryParse(_discountController.text);
    if (orig != null && disc != null && orig > 0 && disc > 0 && disc <= 100) {
      setState(() => _computedOfferPrice = orig - (orig * disc / 100));
    } else {
      setState(() => _computedOfferPrice = null);
    }
  }

  Future<void> _launch() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isPublishing = true);

    final title = _productNameController.text.trim();
    final discount = _discountController.text.trim();
    final offerText = '$title — $discount% OFF';
    final activeUntil = DateTime.now().add(Duration(hours: _durationHours));

    final result = await getIt<FlashDealsRemoteDataSource>().createFlashDeal(
      offer: offerText,
      image: 'https://placehold.co/600x400/F59E0B/FFFFFF/png?text=${Uri.encodeComponent(title)}',
      type: 'DISCOUNT',
      activeUntil: activeUntil,
    );

    if (!mounted) return;
    setState(() => _isPublishing = false);

    if (result is Success<Map<String, dynamic>>) {
      context.read<HomeBloc>().add(LoadHomeData());
      AppSnackBar.show(
        context,
        message: 'Flash Sale launched! Deal is live now.',
        type: SnackBarType.success,
      );
      context.pop();
    } else if (result is Failure<Map<String, dynamic>>) {
      AppSnackBar.show(
        context,
        message: result.exception.message,
        type: SnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);
    final saleColor = isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const AppBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _flashAnimation,
              builder: (_, __) => Opacity(
                opacity: _flashAnimation.value,
                child: Icon(Icons.flash_on_rounded, color: saleColor, size: 20.sp),
              ),
            ),
            SizedBox(width: 1.w),
            Text('Flash Sale', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: GestureDetector(
              onTap: _isPublishing ? null : _launch,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  gradient: _isPublishing
                      ? null
                      : const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]),
                  color: _isPublishing ? Colors.grey.withValues(alpha: 0.3) : null,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isPublishing ? 'Launching…' : 'Launch',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.sp),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Deal Preview Banner ────────────────────────────────────
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFFB45309), const Color(0xFF78350F)]
                        : [const Color(0xFFF59E0B), const Color(0xFFD97706)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.sp),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.4.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '⚡ FLASH DEAL',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10.sp, letterSpacing: 1),
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            _productNameController.text.isNotEmpty
                                ? _productNameController.text
                                : 'Your Deal Name',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.sp),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            _selectedCategory,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (_computedOfferPrice != null) ...[
                          Text(
                            '₹${_originalPriceController.text}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12.sp,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            '₹${_computedOfferPrice!.toStringAsFixed(0)}',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20.sp),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.3.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${_discountController.text}% OFF',
                              style: TextStyle(color: saleColor, fontWeight: FontWeight.bold, fontSize: 10.sp),
                            ),
                          ),
                        ] else
                          Text(
                            'Set price\n& discount',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12.sp),
                            textAlign: TextAlign.right,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.5.h),

              // ── Product Details ────────────────────────────────────────
              _buildSection('Deal Details', borderColor, cardBg, child: Column(
                children: [
                  TextFormField(
                    controller: _productNameController,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
                    decoration: _fieldDecoration('Product / Service Name', Icons.label_outline),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Product name is required' : null,
                  ),
                  Divider(color: borderColor, height: 1),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 2,
                    style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
                    decoration: _fieldDecoration('Short Description (optional)', Icons.description_outlined),
                  ),
                  Divider(color: borderColor, height: 1),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    dropdownColor: cardBg,
                    style: TextStyle(fontSize: 13.sp, color: theme.colorScheme.onSurface),
                    decoration: _fieldDecoration('Category', Icons.category_outlined),
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                ],
              )),
              SizedBox(height: 2.h),

              // ── Pricing ────────────────────────────────────────────────
              _buildSection('Pricing', borderColor, cardBg, child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _originalPriceController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
                          decoration: _fieldDecoration('Original Price (₹)', Icons.currency_rupee),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: TextFormField(
                          controller: _discountController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
                          decoration: _fieldDecoration('Discount (%)', Icons.percent),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Required';
                            final n = double.tryParse(v);
                            if (n == null || n <= 0 || n > 100) return '1–100';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_computedOfferPrice != null) ...[
                    Divider(color: borderColor, height: 20),
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: Colors.green, size: 16.sp),
                        SizedBox(width: 2.w),
                        Text('Offer Price: ', style: TextStyle(fontSize: 13.sp, color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        Text(
                          '₹${_computedOfferPrice!.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: saleColor),
                        ),
                      ],
                    ),
                  ],
                ],
              )),
              SizedBox(height: 2.h),

              // ── Stock & Duration ───────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildSection('Stock (units)', borderColor, cardBg, child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
                      decoration: _fieldDecoration('Qty available', Icons.inventory_2_outlined),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    )),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: _buildSection('Duration', borderColor, cardBg, child: Column(
                      children: [1, 2, 4, 6].map((h) {
                        final isSelected = _durationHours == h;
                        return GestureDetector(
                          onTap: () => setState(() => _durationHours = h),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: EdgeInsets.only(bottom: h != 6 ? 1.h : 0),
                            padding: EdgeInsets.symmetric(vertical: 0.8.h),
                            decoration: BoxDecoration(
                              color: isSelected ? saleColor.withValues(alpha: 0.12) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8.sp),
                              border: Border.all(
                                color: isSelected ? saleColor : borderColor,
                                width: isSelected ? 2 : 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.timer_outlined, size: 13.sp, color: isSelected ? saleColor : theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                                SizedBox(width: 1.w),
                                Text(
                                  '${h}h',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? saleColor : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    )),
                  ),
                ],
              ),
              SizedBox(height: 3.h),

              // ── Launch Button ──────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 6.h,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: _isPublishing
                        ? null
                        : const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]),
                    color: _isPublishing ? Colors.grey.withValues(alpha: 0.3) : null,
                    borderRadius: BorderRadius.circular(14.sp),
                    boxShadow: _isPublishing ? [] : [
                      BoxShadow(color: const Color(0xFFF59E0B).withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _isPublishing ? null : _launch,
                    icon: Icon(
                      _isPublishing ? Icons.hourglass_empty : Icons.flash_on_rounded,
                      color: Colors.white,
                    ),
                    label: Text(
                      _isPublishing ? 'Launching your deal…' : 'Launch Flash Sale Now',
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, Color borderColor, Color cardBg, {required Widget child}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface.withValues(alpha: 0.75))),
        SizedBox(height: 1.h),
        Container(
          padding: EdgeInsets.all(3.5.w),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14.sp),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: child,
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(fontSize: 13.sp),
      prefixIcon: Icon(icon, size: 16.sp),
      border: InputBorder.none,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: 1.2.h),
    );
  }
}
