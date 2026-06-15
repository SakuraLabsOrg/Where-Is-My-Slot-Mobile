import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'recent_business_card.dart';

class RecentBusinessesSection extends StatelessWidget {
  const RecentBusinessesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Map<String, String>> mockRecent = [
      {
        'name': 'The Grand Cafe',
        'category': 'Food & Beverage',
        'imageUrl': 'https://placehold.co/400x300/7C3AED/FFFFFF/png?text=Grand+Cafe',
      },
      {
        'name': 'Urban Fitness',
        'category': 'Health & Fitness',
        'imageUrl': 'https://placehold.co/400x300/22C55E/FFFFFF/png?text=Urban+Fit',
      },
      {
        'name': 'Nike Official',
        'category': 'Fashion & Apparel',
        'imageUrl': 'https://placehold.co/400x300/8B5CF6/FFFFFF/png?text=Nike+Shop',
      },
      {
        'name': 'Zara Store',
        'category': 'Fashion & Apparel',
        'imageUrl': 'https://placehold.co/400x300/FACC15/000000/png?text=Zara+Shop',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Text(
            'Recent Businesses',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onBackground,
            ),
          ),
        ),
        SizedBox(height: 1.5.h),
        SizedBox(
          height: 190,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            itemCount: mockRecent.length,
            itemBuilder: (context, index) {
              final biz = mockRecent[index];
              return RecentBusinessCard(
                businessName: biz['name']!,
                category: biz['category']!,
                imageUrl: biz['imageUrl']!,
                onTap: () => context.push('/offer-detail'),
              );
            },
          ),
        ),
      ],
    );
  }
}
