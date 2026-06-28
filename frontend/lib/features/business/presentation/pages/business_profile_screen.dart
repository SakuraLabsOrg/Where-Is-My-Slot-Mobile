import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/offer_model.dart';
import '../../data/repositories/offer_repository.dart';
import '../../../home/presentation/widgets/offer_feed_card.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/di/dependency_injection.dart';
import '../bloc/business_bloc.dart';
import '../bloc/business_event.dart';
import '../bloc/business_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  @override
  void initState() {
    super.initState();
    getIt<BusinessBloc>().add(BusinessLoadRequested());
    OfferRepository.instance.loadInitialOffers();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Business Profile',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: const AppBackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/business/edit-profile'),
          ),
        ],
      ),
      body: BlocBuilder<BusinessBloc, BusinessState>(
        bloc: getIt<BusinessBloc>(),
        builder: (context, state) {
          final biz = state.activeBusiness;
          if (biz == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cover Photo & Logo Overlay
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Cover photo
                    CachedNetworkImage(
                      imageUrl: biz.images.isNotEmpty ? biz.images.first : AppImages.placeholderBusiness,
                      height: 22.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(height: 22.h, color: Colors.grey[800]),
                    ),
                    // Logo overlap
                    Positioned(
                      bottom: -8.w,
                      left: 5.w,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.scaffoldBackgroundColor, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 12.w,
                          backgroundColor: theme.colorScheme.surface,
                          backgroundImage: CachedNetworkImageProvider(
                            biz.images.isNotEmpty ? biz.images.first : AppImages.placeholderBusiness,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. Metadata details
                Padding(
                  padding: EdgeInsets.fromLTRB(5.w, 11.w, 5.w, 2.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        biz.name,
                                        style: theme.textTheme.headlineMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20.sp,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    SizedBox(width: 1.5.w),
                                    Icon(
                                      Icons.verified,
                                      color: theme.colorScheme.primary,
                                      size: 16.sp,
                                    ),
                                  ],
                                ),
                                Text(
                                  biz.category,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => context.push('/business/edit-profile'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
                              foregroundColor: isDark ? Colors.grey[200] : Colors.grey[800],
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.sp)),
                            ),
                            child: const Text('Edit Details'),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      Text(
                        biz.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13.5.sp,
                          height: 1.4,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                      const Divider(height: 30),

                      // Information Grid
                      _buildInfoRow(Icons.location_on_outlined, '${biz.address}, ${biz.city}, ${biz.state} - ${biz.pincode}'),
                      SizedBox(height: 1.2.h),
                      _buildInfoRow(Icons.phone_outlined, biz.phone),
                      SizedBox(height: 1.2.h),
                      _buildInfoRow(Icons.email_outlined, biz.email),
                      
                      if (biz.parkingAvailable) ...[
                        SizedBox(height: 1.2.h),
                        _buildInfoRow(
                          Icons.local_parking, 
                          'Parking Available • Slots: ${biz.parkingSlots ?? 0}${biz.valetParkingAvailable ? " (Valet capacity: ${biz.valetCapacity ?? 0})" : ""}'
                        ),
                      ],
                      
                      const Divider(height: 40),

                      // Active Offers Header
                      Text(
                        'Active Offers',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Active Offers List
                ValueListenableBuilder<List<Offer>>(
                  valueListenable: OfferRepository.instance.offersNotifier,
                  builder: (context, offers, _) {
                    final activeOffers = offers.where((o) => o.status == 'Active').toList();

                    if (activeOffers.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: const Center(child: Text('No active offers posted.')),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeOffers.length,
                      itemBuilder: (context, index) {
                        final offer = activeOffers[index];
                        return OfferFeedCard(
                          businessName: biz.name,
                          locationText: biz.city,
                          title: offer.title,
                          description: offer.description,
                          imageUrl: offer.images.isNotEmpty ? offer.images.first : AppImages.placeholderOffer,
                          badgeText: 'FLAT ${offer.discountPercentage.toInt()}% OFF',
                        );
                      },
                    );
                  },
                ),
                SizedBox(height: 4.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15.sp, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
        SizedBox(width: 3.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
      ],
    );
  }
}
