import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../flash_sales/domain/entities/flash_sale_entity.dart';
import 'flash_sale_story_card.dart';

class FlashDealsSection extends StatelessWidget {
  final List<FlashDealEntity> deals;
  final bool isLoading;

  const FlashDealsSection({
    super.key,
    this.deals = const [],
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Flash Deals',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 17.5.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Live Now',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 1.5.h),
        SizedBox(
          height: 110,
          child: isLoading
              ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  itemCount: 5,
                  itemBuilder: (_, __) => Padding(
                    padding: EdgeInsets.only(right: 3.w),
                    child: SkeletonLoader(
                      child: Container(
                        width: 80,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.sp),
                        ),
                      ),
                    ),
                  ),
                )
              : deals.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Center(
                        child: Text(
                          'No active flash deals',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      itemCount: deals.length,
                      itemBuilder: (context, index) {
                        final deal = deals[index];
                        return FlashSaleStoryCard(
                          storyId: deal.id,
                          businessName: deal.businessId, // businessName not in API
                          offerTitle: deal.offer,
                          imageUrl: deal.image,
                          timeRemaining: deal.timeRemaining,
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
