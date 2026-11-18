import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../../core/presentation/widgets/app_button.dart';
import '../../../../../core/presentation/widgets/app_empty_state.dart';
import '../../../../posts/domain/entities/post_entity.dart';
import '../../pages/profile_posts_feed_screen.dart';

/// BusinessOffersTab displays promo deal cards and 3-column posts photo grid.
/// Tapping any post image opens ProfilePostsFeedScreen at that index.
class BusinessOffersTab extends StatelessWidget {
  final List<dynamic> offers;
  final List<PostEntity> posts;
  final String businessName;

  const BusinessOffersTab({
    super.key,
    required this.offers,
    this.posts = const [],
    this.businessName = '',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (offers.isEmpty && posts.isEmpty) {
      return const AppEmptyState(
        title: 'No Deals or Posts Yet',
        description: 'Check back soon for exclusive deals, offers, and posts.',
        icon: Icons.local_offer_rounded,
      );
    }

    return CustomScrollView(
      slivers: [
        if (offers.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(12.0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final offer = offers[index];
                  final title = offer.offer ?? 'Special Promotion';
                  final image = offer.image ?? 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80';
                  final timeRemaining = offer.timeRemaining ?? 'Limited Time';

                  return AppGlassCard(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: image,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 80,
                              height: 80,
                              color: isDark ? Colors.white10 : Colors.grey.shade200,
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 80,
                              height: 80,
                              color: isDark ? AppColors.darkCardBackground : Colors.grey.shade100,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.local_offer_outlined,
                                color: isDark ? Colors.white30 : Colors.grey.shade400,
                              ),
                            ),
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
                                  'FEATURED DEAL',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.black),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.timer_outlined, size: 12, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    timeRemaining,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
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
                  );
                },
                childCount: offers.length,
              ),
            ),
          ),
        if (posts.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4.0,
                mainAxisSpacing: 4.0,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final post = posts[index];
                  final imageUrl = post.image ?? '';

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProfilePostsFeedScreen(
                            posts: posts,
                            initialIndex: index,
                            title: "$businessName's Posts",
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl.isNotEmpty
                            ? imageUrl
                            : 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=400&q=80',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                          alignment: Alignment.center,
                          child: const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: const Icon(Icons.storefront_rounded, color: AppColors.primary),
                        ),
                      ),
                    ),
                  );
                },
                childCount: posts.length,
              ),
            ),
          ),
      ],
    );
  }
}
