import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_badge.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

/// ExploreContinueDiscoveryFeed provides a dynamic, non-repetitive discovery feed
/// with alternating wide banners, dual compact tiles, and spotlight modules.
class ExploreContinueDiscoveryFeed extends StatelessWidget {
  final List<ListedBusiness> businesses;

  const ExploreContinueDiscoveryFeed({
    super.key,
    required this.businesses,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (businesses.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accentYellow.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.explore_rounded, color: AppColors.accentYellow, size: 18),
              ),
              const SizedBox(width: 8),
              Text(
                'Continue Exploring',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: _calculateFeedCount(businesses.length),
          itemBuilder: (context, index) {
            return _buildFeedItem(context, index, isDark);
          },
        ),
      ],
    );
  }

  int _calculateFeedCount(int total) {
    if (total == 0) return 0;
    return (total / 2).ceil() + (total > 3 ? 1 : 0);
  }

  Widget _buildFeedItem(BuildContext context, int index, bool isDark) {
    final patternIndex = index % 3;

    if (patternIndex == 0 && index < businesses.length) {
      final biz = businesses[index];
      return _buildWideFeaturedCard(context, biz, isDark);
    } else if (patternIndex == 1 && (index * 2) < businesses.length) {
      final biz1 = businesses[(index * 2) % businesses.length];
      final biz2Index = ((index * 2) + 1) % businesses.length;
      final biz2 = businesses[biz2Index];
      return _buildDualTileRow(context, biz1, biz2, isDark);
    } else {
      final bizIndex = index % businesses.length;
      final biz = businesses[bizIndex];
      return _buildSpotlightBanner(context, biz, isDark);
    }
  }

  Widget _buildWideFeaturedCard(BuildContext context, ListedBusiness biz, bool isDark) {
    final image = biz.coverPhoto ??
        (biz.images.isNotEmpty
            ? biz.images.first
            : 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80');

    return GestureDetector(
      onTap: () => context.push('/business/profile-detail', extra: biz),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: isDark ? const Color(0xFF1E1E26) : Colors.grey[300],
                  child: const Icon(Icons.storefront_rounded, size: 44, color: AppColors.primary),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black26, Colors.black87],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    biz.category.toUpperCase(),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black),
                  ),
                ),
              ),
              if (biz.parkingAvailable)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.local_parking_rounded, size: 12, color: AppColors.accentGreen),
                        SizedBox(width: 4),
                        Text('PARKING', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              Positioned(
                bottom: 14,
                left: 14,
                right: 14,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: Text(
                        biz.name.isNotEmpty ? biz.name[0] : 'S',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  biz.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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
                          Text(
                            biz.timings?['close'] != null
                                ? '${biz.city} • Closes ${biz.timings!['close']}'
                                : biz.city,
                            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDualTileRow(BuildContext context, ListedBusiness b1, ListedBusiness b2, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(child: _buildCompactTile(context, b1, isDark)),
          const SizedBox(width: 12),
          Expanded(child: _buildCompactTile(context, b2, isDark)),
        ],
      ),
    );
  }

  Widget _buildCompactTile(BuildContext context, ListedBusiness biz, bool isDark) {
    final image = biz.images.isNotEmpty ? biz.images.first : 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=400&q=80';

    return GestureDetector(
      onTap: () => context.push('/business/profile-detail', extra: biz),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBackground : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
              child: SizedBox(
                height: 85,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: image,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: isDark ? const Color(0xFF1E1E26) : Colors.grey[300],
                    child: const Icon(Icons.storefront_rounded, size: 30, color: AppColors.primary),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          biz.name,
                          style: TextStyle(
                            fontSize: 12.5,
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
                      fontSize: 10.5,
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
  }

  Widget _buildSpotlightBanner(BuildContext context, ListedBusiness biz, bool isDark) {
    return GestureDetector(
      onTap: () => context.push('/business/profile-detail', extra: biz),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [const Color(0xFFFFFBEB), const Color(0xFFFEF3C7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.accentYellow.withValues(alpha: 0.4), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.accentYellow,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star_rounded, color: Colors.black, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          biz.name,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.primaryText,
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
                    biz.tagline != null && biz.tagline!.isNotEmpty
                        ? biz.tagline!
                        : 'Popular verified store in ${biz.city}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryText,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'View',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
