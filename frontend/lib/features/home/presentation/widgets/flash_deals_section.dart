import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../flash_sales/domain/entities/flash_sale_entity.dart';
import 'flash_sale_story_card.dart';

class FlashDealsSection extends StatefulWidget {
  final List<FlashDealEntity> deals;
  final bool isLoading;

  const FlashDealsSection({
    super.key,
    this.deals = const [],
    this.isLoading = false,
  });

  @override
  State<FlashDealsSection> createState() => _FlashDealsSectionState();
}

class _FlashDealsSectionState extends State<FlashDealsSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnimation =
        Tween<double>(begin: 0.5, end: 1.0).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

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
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Row(
                children: [
                  FadeTransition(
                    opacity: _pulseAnimation,
                    child: Container(
                      width: 2.w,
                      height: 2.w,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 1.5.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 2.5.w, vertical: 0.6.h),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12.sp),
                    ),
                    child: Text(
                      'LIVE NOW',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 1.5.h),
        SizedBox(
          height: 110,
          child: widget.isLoading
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
              : widget.deals.isEmpty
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
                      itemCount: widget.deals.length,
                      itemBuilder: (context, index) {
                        final deal = widget.deals[index];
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
