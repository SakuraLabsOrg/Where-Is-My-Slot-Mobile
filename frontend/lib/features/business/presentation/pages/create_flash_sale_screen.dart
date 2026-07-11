import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';

class CreateFlashSaleScreen extends StatefulWidget {
  const CreateFlashSaleScreen({super.key});

  @override
  State<CreateFlashSaleScreen> createState() => _CreateFlashSaleScreenState();
}

class _CreateFlashSaleScreenState extends State<CreateFlashSaleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _discountController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _offerPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  
  bool _isPublishing = false;

  void _calculateOfferPrice() {
    final orig = double.tryParse(_originalPriceController.text) ?? 0.0;
    final disc = double.tryParse(_discountController.text) ?? 0.0;
    if (orig > 0.0 && disc > 0.0) {
      final off = orig - (orig * (disc / 100.0));
      _offerPriceController.text = off.toStringAsFixed(2);
    }
  }

  void _saveFlashSale() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isPublishing = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    
    if (mounted) {
      setState(() => _isPublishing = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Flash sale launched successfully!')));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Flash Sale'),
        actions: [
          TextButton(
            onPressed: _isPublishing ? null : _saveFlashSale,
            child: Text(
              _isPublishing ? 'Launching...' : 'Launch',
              style: TextStyle(
                color: _isPublishing ? Colors.grey : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _productNameController,
                decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Please enter product name' : null,
              ),
              SizedBox(height: 2.h),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _originalPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Original Price (₹)', border: OutlineInputBorder()),
                      onChanged: (_) => _calculateOfferPrice(),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: TextFormField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Discount (%)', border: OutlineInputBorder()),
                      onChanged: (_) => _calculateOfferPrice(),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),

              TextFormField(
                controller: _offerPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Calculated Offer Price (₹)', border: OutlineInputBorder()),
                readOnly: true,
              ),
              SizedBox(height: 2.h),

              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total Stock Quantity (units)', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Please specify stock quantity' : null,
              ),
              SizedBox(height: 3.h),

              const Text('Start / End Timers:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 1.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Start: Now'),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('End: In 2 Hours'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
