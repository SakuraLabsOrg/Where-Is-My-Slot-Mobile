import 'package:flutter/material.dart';
import 'business_identity_step.dart';

class BusinessInfoStep extends StatelessWidget {
  final VoidCallback onNext;

  const BusinessInfoStep({
    super.key,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return BusinessIdentityStep(onNext: onNext);
  }
}
