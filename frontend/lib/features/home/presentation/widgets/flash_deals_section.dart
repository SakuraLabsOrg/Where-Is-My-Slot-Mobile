import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'flash_sale_story_card.dart';

class FlashDealsSection extends StatefulWidget {
  const FlashDealsSection({super.key});

  @override
  State<FlashDealsSection> createState() => _FlashDealsSectionState();
}

class _FlashDealsSectionState extends State<FlashDealsSection> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final List<Map<String, String>> mockStories = [
      {
        'id': 's1',
        'businessName': 'Nike Store',
        'offerTitle': 'Flat 50% Off',
        'imageUrl': 'https://placehold.co/150x150/7C3AED/FFFFFF/png?text=Nike',
        'timeRemaining': '45m',
      },
      {
        'id': 's2',
        'businessName': 'Truffles',
        'offerTitle': 'Free Fries',
        'imageUrl': 'https://placehold.co/150x150/22C55E/FFFFFF/png?text=Truffles',
        'timeRemaining': '15m',
      },
      {
        'id': 's3',
        'businessName': 'Zara Shop',
        'offerTitle': 'Summer Sale',
        'imageUrl': 'https://placehold.co/150x150/8B5CF6/FFFFFF/png?text=Zara',
        'timeRemaining': '2h',
      },
      {
        'id': 's4',
        'businessName': 'Toit Brew',
        'offerTitle': '1+1 Craft Beer',
        'imageUrl': 'https://placehold.co/150x150/FACC15/000000/png?text=Toit',
        'timeRemaining': '30m',
      },
      {
        'id': 's5',
        'businessName': 'Cult Fit',
        'offerTitle': 'Free Workout',
        'imageUrl': 'https://placehold.co/150x150/EF4444/FFFFFF/png?text=Cult',
        'timeRemaining': '1h',
      },
    ];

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
                'Flash Sales Live',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              
              // Pulsing Live Indicator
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
                    padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.6.h),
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
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            itemCount: mockStories.length,
            itemBuilder: (context, index) {
              final story = mockStories[index];
              return FlashSaleStoryCard(
                storyId: story['id']!,
                businessName: story['businessName']!,
                offerTitle: story['offerTitle']!,
                imageUrl: story['imageUrl']!,
                timeRemaining: story['timeRemaining']!,
              );
            },
          ),
        ),
      ],
    );
  }
}
