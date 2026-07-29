import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_badge.dart';
import '../../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../../core/presentation/widgets/app_avatar.dart';

/// BusinessHeaderBanner displays the immersive cover photo, store logo overlay,
/// store name, category tag, and verification status.
class BusinessHeaderBanner extends StatelessWidget {
  final String name;
  final String category;
  final String? coverPhoto;
  final String? logo;
  final bool isVerified;
  final VoidCallback onInfoTap;

  const BusinessHeaderBanner({
    super.key,
    required this.name,
    required this.category,
    this.coverPhoto,
    this.logo,
    this.isVerified = true,
    required this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cover = coverPhoto ??
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80';

    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      leading: const Padding(
        padding: EdgeInsets.all(8.0),
        child: AppBackButton(color: Colors.white),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
          onPressed: onInfoTap,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(imageUrl: cover, fit: BoxFit.cover),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black45, Colors.transparent, Colors.black87],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  AppAvatar(
                    imageUrl: logo,
                    name: name,
                    radius: 32,
                    showStatusRing: true,
                    statusRingColor: AppColors.accentYellow,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isVerified) ...[
                              const SizedBox(width: 4),
                              const AppBadge(type: AppBadgeType.verified),
                            ],
                          ],
                        ),
                        Text(
                          category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentYellow,
                          ),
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
    );
  }
}
