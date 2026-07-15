import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../onboarding/data/repositories/business_repository.dart';
import 'popular_business_card.dart';

class PopularNearYouSection extends StatelessWidget {
  final List<ListedBusiness> businesses;
  final bool isLoading;

  const PopularNearYouSection({
    super.key,
    this.businesses = const [],
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Text(
            'Popular Near You',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        SizedBox(height: 1.5.h),
        SizedBox(
          height: 180,
          child: isLoading
              ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  itemCount: 3,
                  itemBuilder: (_, __) => Padding(
                    padding: EdgeInsets.only(right: 4.w),
                    child: SkeletonLoader(
                      child: Container(
                        width: 42.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.sp),
                        ),
                      ),
                    ),
                  ),
                )
              : businesses.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Center(
                        child: Text(
                          'No businesses near you',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      itemCount: businesses.length,
                      itemBuilder: (context, index) {
                        final biz = businesses[index];
                        final img = biz.images.isNotEmpty
                            ? biz.images.first
                            : 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=400&q=80';
                        return PopularBusinessCard(
                          businessName: biz.name,
                          category: biz.category,
                          imageUrl: img,
                          onNavigate: () {},
                          onTap: () => context.push('/business/profile-detail', extra: biz),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
