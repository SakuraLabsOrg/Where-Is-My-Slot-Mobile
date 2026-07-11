import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SkeletonLoader extends StatelessWidget {
  final Widget child;

  const SkeletonLoader({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: child,
    );
  }

  // Stories skeleton loader (Horizontal circles)
  static Widget buildStoriesSkeleton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      child: SizedBox(
        height: 12.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.only(right: 4.w),
              child: SkeletonLoader(
                child: Column(
                  children: [
                    Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Container(
                      width: 12.w,
                      height: 1.5.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4.sp),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Feed card skeleton loader
  static Widget buildFeedCardSkeleton(BuildContext context) {
    Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      child: SkeletonLoader(
        child: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 12.w,
                    height: 12.w,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 35.w,
                        height: 2.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4.sp),
                        ),
                      ),
                      SizedBox(height: 0.8.h),
                      Container(
                        width: 20.w,
                        height: 1.5.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4.sp),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              // Media Card
              Container(
                width: double.infinity,
                height: 25.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.sp),
                ),
              ),
              SizedBox(height: 2.h),
              // Text Content Lines
              Container(
                width: 70.w,
                height: 2.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.sp),
                ),
              ),
              SizedBox(height: 1.h),
              Container(
                width: double.infinity,
                height: 1.5.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.sp),
                ),
              ),
              SizedBox(height: 0.8.h),
              Container(
                width: 45.w,
                height: 1.5.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Business Carousel Skeleton Loader
  static Widget buildBusinessCarouselSkeleton(BuildContext context) {
    return SizedBox(
      height: 22.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        itemCount: 3,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: SkeletonLoader(
              child: Container(
                width: 45.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.sp),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Profile Header & Feed Skeleton Loader
  static Widget buildProfileSkeleton(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonLoader(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                height: 22.h,
                color: Colors.white,
              ),
              Positioned(
                bottom: -8.w,
                left: 6.w,
                child: Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLoader(
                child: Container(
                  width: 40.w,
                  height: 3.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ),
              ),
              SizedBox(height: 1.h),
              SkeletonLoader(
                child: Container(
                  width: 75.w,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
              SkeletonLoader(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 5.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.sp),
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Container(
                        height: 5.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  // Guest / Not-signed-in Profile Skeleton
  // Matches the sign-in card layout shown when no user session is found.
  static Widget buildGuestProfileSkeleton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(5.w, 4.h, 5.w, 2.h),
      child: SkeletonLoader(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon circle placeholder
              Container(
                width: 18.w,
                height: 18.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(height: 2.5.h),
              // Title placeholder
              Container(
                width: 55.w,
                height: 2.8.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ),
              SizedBox(height: 1.5.h),
              // Subtitle line 1
              Container(
                width: 80.w,
                height: 1.8.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
              SizedBox(height: 0.8.h),
              // Subtitle line 2
              Container(
                width: 65.w,
                height: 1.8.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
              SizedBox(height: 3.5.h),
              // Sign-in button placeholder
              Container(
                width: double.infinity,
                height: 5.5.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Parking Details / Reserve Slot Skeleton
  static Widget buildParkingDetailsSkeleton(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(5.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Parking name
          SkeletonLoader(
            child: Container(
              width: 60.w,
              height: 3.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6.sp),
              ),
            ),
          ),
          SizedBox(height: 1.h),
          // Address
          SkeletonLoader(
            child: Container(
              width: 80.w,
              height: 2.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.sp),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Distance + fee row
          SkeletonLoader(
            child: Row(
              children: [
                Container(
                  width: 35.w,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 20.w,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 3.h),
          // Floor tab chips
          SkeletonLoader(
            child: Row(
              children: List.generate(2, (i) => Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Container(
                  width: 22.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.sp),
                  ),
                ),
              )),
            ),
          ),
          SizedBox(height: 3.h),
          // "Select your Slot" label
          SkeletonLoader(
            child: Container(
              width: 35.w,
              height: 2.2.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.sp),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Slot grid shimmer
          SkeletonLoader(
            child: Wrap(
              spacing: 3.w,
              runSpacing: 1.5.h,
              children: List.generate(12, (_) => Container(
                width: 18.w,
                height: 8.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.sp),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}
