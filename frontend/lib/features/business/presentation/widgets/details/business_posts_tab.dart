import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_empty_state.dart';
import '../../../../posts/domain/entities/post_entity.dart';
import '../../pages/profile_posts_feed_screen.dart';

/// BusinessPostsTab displays posts as an Instagram-style 3-column image grid.
/// Tapping any post thumbnail opens ProfilePostsFeedScreen at that index.
class BusinessPostsTab extends StatelessWidget {
  final List<PostEntity> posts;
  final String businessName;

  const BusinessPostsTab({
    super.key,
    required this.posts,
    required this.businessName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (posts.isEmpty) {
      return const AppEmptyState(
        title: 'No Posts Yet',
        description: 'This store has not published any posts yet.',
        icon: Icons.photo_library_outlined,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4.0,
        mainAxisSpacing: 4.0,
        childAspectRatio: 1.0,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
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
              errorWidget: (context, url, error) => Container(
                color: theme.colorScheme.surfaceContainerHighest,
                alignment: Alignment.center,
                child: const Icon(Icons.storefront_rounded, color: AppColors.primary),
              ),
            ),
          ),
        );
      },
    );
  }
}
