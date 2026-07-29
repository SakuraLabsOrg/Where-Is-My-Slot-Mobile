import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';

class ParkingDetailsHeader extends StatelessWidget {
  final String title;
  final String shopName;
  final String address;
  final String? imageUrl;
  final double rating;
  final VoidCallback onBackTap;

  const ParkingDetailsHeader({
    super.key,
    required this.title,
    required this.shopName,
    required this.address,
    this.imageUrl,
    this.rating = 4.8,
    required this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;
    final headerHeight = 220 + topPadding;
    final cover = imageUrl ?? 'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80';

    return Stack(
      children: [
        SizedBox(
          height: headerHeight,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: cover,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(
              color: isDark ? const Color(0xFF1E1E26) : Colors.grey[300],
              child: const Icon(Icons.local_parking_rounded, size: 64, color: AppColors.primary),
            ),
          ),
        ),
        Container(
          height: headerHeight,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black38, Colors.black87],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          top: topPadding + 10,
          left: 16,
          child: GestureDetector(
            onTap: onBackTap,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentYellow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SMART PARKING HUB',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '$shopName • $address',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
