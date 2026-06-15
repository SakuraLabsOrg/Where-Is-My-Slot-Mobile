import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'popular_business_card.dart';

class PopularNearYouSection extends StatelessWidget {
  const PopularNearYouSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Map<String, String>> mockPopular = [
      {
        'name': 'Starbucks Cafe',
        'rating': '4.5',
        'distance': '150m away',
        'imageUrl': 'https://placehold.co/400x300/7C3AED/FFFFFF/png?text=Starbucks',
      },
      {
        'name': 'Puma Store',
        'rating': '4.3',
        'distance': '600m away',
        'imageUrl': 'https://placehold.co/400x300/22C55E/FFFFFF/png?text=Puma+Store',
      },
      {
        'name': 'Truffles Burger',
        'rating': '4.8',
        'distance': '800m away',
        'imageUrl': 'https://placehold.co/400x300/8B5CF6/FFFFFF/png?text=Truffles+Burger',
      },
      {
        'name': 'Zudio Fashion',
        'rating': '4.6',
        'distance': '1.1 km away',
        'imageUrl': 'https://placehold.co/400x300/FACC15/000000/png?text=Zudio+Fashion',
      },
    ];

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
              color: theme.colorScheme.onBackground,
            ),
          ),
        ),
        SizedBox(height: 1.5.h),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            itemCount: mockPopular.length,
            itemBuilder: (context, index) {
              final biz = mockPopular[index];
              return PopularBusinessCard(
                businessName: biz['name']!,
                rating: biz['rating']!,
                distance: biz['distance']!,
                imageUrl: biz['imageUrl']!,
                onNavigate: () {},
                onTap: () => context.push('/offer-detail'),
              );
            },
          ),
        ),
      ],
    );
  }
}
