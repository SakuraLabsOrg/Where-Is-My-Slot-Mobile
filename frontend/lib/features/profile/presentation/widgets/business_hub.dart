import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_event.dart';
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
      bloc: getIt<BusinessBloc>(),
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
    final active = state.activeBusiness ?? state.ownedBusinesses.first;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Businesses',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showSwitchSheet(context, state),
                icon: Icon(Icons.swap_horiz, size: 16.sp, color: theme.colorScheme.primary),
                label: Text(
                  'Switch',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),

          // Active Business Details Card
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
                      active.name,
                      style: TextStyle(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${active.category} • ${active.city}',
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
                  color: Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ACTIVE',
                  style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.5.h),

          // Primary Dashboard Trigger Action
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
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 1.5.h),

          // Secondary Create Another Business button
          SizedBox(
            width: double.infinity,
            height: 5.2.h,
            child: OutlinedButton(
              onPressed: () => context.push('/onboarding/basics'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: borderColor, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.sp),
                ),
              ),
              child: Text(
                'Create Another Business',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSwitchSheet(BuildContext context, BusinessState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 2.h),
              Text(
                'Select Business Profile',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              Divider(height: 3.h),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.ownedBusinesses.length,
                  itemBuilder: (context, index) {
                    final b = state.ownedBusinesses[index];
                    final isActive = b.email == state.activeBusiness?.email;
                    return ListTile(
                      leading: Icon(
                        Icons.store_rounded,
                        color: isActive ? const Color(0xFFFACC15) : Colors.grey,
                      ),
                      title: Text(
                        b.name,
                        style: TextStyle(
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(b.category),
                      trailing: isActive
                          ? const Icon(Icons.check_circle_rounded, color: Color(0xFFFACC15))
                          : null,
                      onTap: () {
                        getIt<BusinessBloc>().add(BusinessSwitchRequested(b));
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
