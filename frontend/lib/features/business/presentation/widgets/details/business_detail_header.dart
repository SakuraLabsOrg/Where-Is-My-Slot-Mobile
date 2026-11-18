import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_badge.dart';
import '../../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../../core/presentation/widgets/app_avatar.dart';
import '../../../../home/presentation/widgets/subscribe_button.dart';

/// BusinessDetailHeader displays an elegant, UX-focused hero cover with store avatar,
/// verified badge, star ratings, category info, and top-bar actions.
class BusinessDetailHeader extends StatefulWidget {
  final String name;
  final String category;
  final String? coverPhoto;
  final String? logo;
  final bool isVerified;
  final String location;

  const BusinessDetailHeader({
    super.key,
    required this.name,
    required this.category,
    this.coverPhoto,
    this.logo,
    this.isVerified = true,
    required this.location,
  });

  @override
  State<BusinessDetailHeader> createState() => _BusinessDetailHeaderState();
}

class _BusinessDetailHeaderState extends State<BusinessDetailHeader> {
  bool _isNotified = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cover = widget.coverPhoto ??
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80';

    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      backgroundColor: theme.scaffoldBackgroundColor,
      leading: const Padding(
        padding: EdgeInsets.all(8.0),
        child: AppBackButton(size: 36),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 6.0),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Colors.black.withValues(alpha: 0.45),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                _isNotified ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                size: 20,
                color: _isNotified ? AppColors.accentYellow : Colors.white,
              ),
              onPressed: () {
                setState(() => _isNotified = !_isNotified);
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Colors.black.withValues(alpha: 0.45),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.share_outlined, size: 19, color: Colors.white),
              onPressed: () {},
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: cover,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.grey[300],
                child: const Icon(Icons.storefront_rounded, size: 48, color: AppColors.primary),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black54, Colors.transparent, Colors.black87],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              bottom: 14,
              left: 16,
              right: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppAvatar(
                    imageUrl: widget.logo,
                    name: widget.name,
                    radius: 32,
                    showStatusRing: true,
                    statusRingColor: AppColors.accentYellow,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Store Name & Verified Badge
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.name,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.isVerified) ...[
                              const SizedBox(width: 6),
                              const AppBadge(type: AppBadgeType.verified),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        // Category & Rating
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.category,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accentYellow,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Text(' • ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            const Text('4.8', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                            const Icon(Icons.star_rounded, color: AppColors.accentYellow, size: 13),
                            Text(' (256)', style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.white70)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.location} • Open till 10:30 PM',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const SubscribeButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
