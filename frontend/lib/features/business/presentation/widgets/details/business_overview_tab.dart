import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../../core/presentation/widgets/app_button.dart';
import '../../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;

/// BusinessOverviewTab displays Overview content:
/// Today's Highlights, Featured Offer Card, and Popular Services.
class BusinessOverviewTab extends StatelessWidget {
  final ListedBusiness business;

  const BusinessOverviewTab({
    super.key,
    required this.business,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final highlights = [
      {'icon': Icons.circle, 'iconColor': AppColors.accentGreen, 'label': 'Open Now', 'sub': 'Closes 10:30 PM'},
      {'icon': Icons.local_offer_outlined, 'iconColor': AppColors.accentYellowDark, 'label': 'Active Offers', 'sub': '5 Running'},
      {'icon': Icons.local_parking_rounded, 'iconColor': AppColors.blueAction, 'label': 'Parking', 'sub': '${business.parkingSlots ?? 12} Slots'},
      {'icon': Icons.star_rounded, 'iconColor': AppColors.warningOrange, 'label': 'Rating', 'sub': '4.8 / 5'},
    ];

    final services = [
      {'title': 'Standard Service', 'price': '₹599', 'icon': Icons.cleaning_services_rounded},
      {'title': 'Express Booking', 'price': '₹399', 'icon': Icons.build_rounded},
      {'title': 'Premium Pass', 'price': '₹499', 'icon': Icons.bolt_rounded},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's Highlights Header
          Row(
            children: const [
              Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 18),
              SizedBox(width: 6),
              Text(
                "Today's Highlights",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Highlights Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.3,
            ),
            itemCount: highlights.length,
            itemBuilder: (context, index) {
              final item = highlights[index];
              return AppGlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Icon(item['icon'] as IconData, color: item['iconColor'] as Color, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['label'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            item['sub'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),

          // Featured Offer Section
          Text(
            'Featured Offer',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          AppGlassCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=300&q=80',
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentYellow,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '20% OFF',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Weekend Special',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                      Text(
                        'Get 20% off on all items this weekend.',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  text: 'View Offer',
                  variant: AppButtonVariant.primary,
                  isFullWidth: false,
                  height: 36,
                  borderRadius: 10,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Popular Services Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Popular Services',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              Text(
                'View all',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: services.map((s) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: AppGlassCard(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(s['icon'] as IconData, color: AppColors.primary, size: 20),
                        const SizedBox(height: 8),
                        Text(
                          s['title'] as String,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s['price'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.accentGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
