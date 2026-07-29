import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../posts/domain/entities/post_entity.dart';
import '../../../../home/presentation/widgets/heart_button.dart';
import '../../../../home/presentation/widgets/bookmark_button.dart';

/// CompactBusinessPostCard displays clean, compact post cards inside the Business Profile
/// WITHOUT repeating store header logo, name, or follow buttons.
class CompactBusinessPostCard extends StatelessWidget {
  final PostEntity post;

  const CompactBusinessPostCard({
    super.key,
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image banner
          if (post.image != null && post.image!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: post.image!,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 8),

          // Caption Text
          Text(
            post.text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
              height: 1.3,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Action row
          Row(
            children: [
              HeartButton(post: post),
              const SizedBox(width: 4),
              Text(
                '${post.views}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                ),
              ),
              const SizedBox(width: 14),
              Icon(
                CupertinoIcons.chat_bubble,
                size: 18,
                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              ),
              const SizedBox(width: 14),
              Icon(
                CupertinoIcons.paperplane,
                size: 18,
                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              ),
              const Spacer(),
              const BookmarkButton(),
            ],
          ),
        ],
      ),
    );
  }
}
