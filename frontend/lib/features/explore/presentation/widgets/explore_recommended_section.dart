import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_badge.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

class ExploreRecommendedSection extends StatelessWidget {
  final List<ListedBusiness> businesses;

  const ExploreRecommendedSection({
    super.key,
    required this.businesses,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (businesses.isEmpty) return const SizedBox.shrink();

    final recommendedList = businesses.skip(1).take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recommended For You',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.primary),
            ],
          ),
        ),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: recommendedList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final biz = recommendedList[index];
              final image = biz.images.isNotEmpty ? biz.images.first : 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=400&q=80';

              return GestureDetector(
                onTap: () => context.push('/business/profile-detail', extra: biz),
                child: Container(
                  width: 200,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCardBackground : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                        child: SizedBox(
                          height: 90,
                          width: double.infinity,
                          child: CachedNetworkImage(
                            imageUrl: image,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              color: isDark ? const Color(0xFF1E1E26) : Colors.grey[300],
                              child: const Icon(Icons.storefront_rounded, size: 32, color: AppColors.primary),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    biz.name,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (biz.isVerified) ...[
                                  const SizedBox(width: 4),
                                  const AppBadge(type: AppBadgeType.verified),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${biz.category} • ${biz.city}',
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
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
