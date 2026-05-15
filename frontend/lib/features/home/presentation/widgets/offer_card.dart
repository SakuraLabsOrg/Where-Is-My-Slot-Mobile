import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => GoRouter.of(context).push('/offer-detail'),
      child: Container(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: AppSizes.lg),
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Row(
                children: [
                CircleAvatar(
                  radius: 6.w,
                  backgroundImage: const CachedNetworkImageProvider(AppImages.placeholderBusiness),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Used Car Store',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Row(
                        children: [
                          Icon(
                            AppIcons.locationPin,
                            size: 14.sp,
                            color: AppColors.secondaryText,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            '320m away • Brigade Road',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(AppIcons.moreOptions, color: AppColors.secondaryText, size: 18.sp),
              ],
              ),
            ),
            const SizedBox(height: AppSizes.md),
            
            // Image Section
            Stack(
              children: [
                Image.file(
                  File('/Users/nadeerep/.gemini/antigravity/brain/98eb2c19-42e2-405c-999b-ffc4d69cebeb/blue_car_offer_1778823037521.png'),
                  height: 35.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                // Badges Top-Left
                Positioned(
                  top: 12,
                  left: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBadge('NEW DROP', AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action Row
                  Row(
                    children: [
                      Icon(Icons.favorite_border, color: AppColors.primaryText, size: 22.sp),
                SizedBox(width: 4.w),
                Transform.rotate(
                  angle: -0.5,
                  child: Icon(Icons.send_outlined, color: AppColors.primaryText, size: 22.sp),
                ),
                const Spacer(),
                Icon(Icons.bookmark_border, color: AppColors.primaryText, size: 22.sp),
              ],
            ),
            SizedBox(height: 1.h),
            
            // Offer Title & Description
            Text(
              'Air Jordan 1 High OG 👟',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Limited stock available in-store. Reserve your pair now before they run out.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: AppColors.secondaryText,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSizes.md),
            
            // Bottom Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.access_time, color: AppColors.primaryText, size: 18.sp),
                    label: Text(
                      'Reserve',
                      style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold, fontSize: 15.sp),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9), // Slate 100
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.sp),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: Transform.rotate(
                      angle: -0.5,
                      child: Icon(Icons.send_outlined, color: Colors.white, size: 18.sp),
                    ),
                    label: Text(
                      AppStrings.navigate,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15.sp),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary, // Solid purple
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.sp),
                      ),
                    ),
                  ),
                ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
