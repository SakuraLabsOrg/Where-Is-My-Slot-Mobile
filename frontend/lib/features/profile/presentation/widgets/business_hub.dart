import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_state.dart';

class BusinessHub extends StatelessWidget {
  final bool isDark;

  const BusinessHub({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBg = isDark ? const Color(0xFF242424) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    return BlocBuilder<BusinessBloc, BusinessState>(
      builder: (context, state) {
        if (state.ownedBusinesses.isEmpty) {
          return _buildOnboardingHub(context, theme, cardBg, borderColor);
        } else {
          return _buildManagementHub(context, theme, state, cardBg, borderColor);
        }
      },
    );
  }

  Widget _buildOnboardingHub(
    BuildContext context,
    ThemeData theme,
    Color cardBg,
    Color borderColor,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.store_rounded,
                  color: const Color(0xFFFACC15),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                'List Your Business',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          Text(
            'Reach nearby local crowds, publish flash offers instantly, view search analytics, and share parking capacity updates.',
            style: TextStyle(
              fontSize: 13.5.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              height: 1.4,
            ),
          ),
          SizedBox(height: 2.5.h),
          SizedBox(
            width: double.infinity,
            height: 5.5.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14.sp),
              ),
              child: ElevatedButton(
                onPressed: () => context.push('/onboarding/basics'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.sp),
                  ),
                ),
                child: Text(
                  'List Business Now',
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementHub(
    BuildContext context,
    ThemeData theme,
    BusinessState state,
    Color cardBg,
    Color borderColor,
  ) {
    final business = state.activeBusiness ?? state.ownedBusinesses.first;
    final isPending = business.status == 'PENDING';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Business',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          SizedBox(height: 1.5.h),

          // Business Details Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 12.w,
                width: 12.w,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.sp),
                ),
                child: Icon(Icons.storefront_rounded, color: theme.colorScheme.primary, size: 20.sp),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name,
                      style: TextStyle(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${business.category} • ${business.city}',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: isPending
                      ? Colors.orange.withValues(alpha: 0.15)
                      : Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPending ? 'PENDING' : 'ACTIVE',
                  style: TextStyle(
                    color: isPending ? Colors.orange : Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.5.h),

          // Dashboard CTA / Waiting Message
          if (isPending)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.5.w),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.sp),
                border: Border.all(
                  color: Colors.orange.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.hourglass_empty_rounded, color: Colors.orange, size: 16.sp),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      'Waiting for admin approval. You will access your merchant tools once approved.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: isDark ? Colors.orange[200] : Colors.orange[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 5.5.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(14.sp),
                ),
                child: ElevatedButton(
                  onPressed: () => context.push('/business/dashboard'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.sp),
                    ),
                  ),
                  child: Text(
                    'Go to Business Dashboard',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          SizedBox(height: 1.2.h),
          SizedBox(
            width: double.infinity,
            height: 5.h,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/business/profile'),
              icon: Icon(Icons.visibility_outlined, size: 17.sp),
              label: Text(
                'Preview Public Profile',
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                side: BorderSide(color: borderColor, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.sp),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
