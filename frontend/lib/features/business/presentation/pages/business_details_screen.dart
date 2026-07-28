import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import 'profile_posts_feed_screen.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

class BusinessDetailsScreen extends StatefulWidget {
  final ListedBusiness business;

  const BusinessDetailsScreen({
    super.key,
    required this.business,
  });

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  ListedBusiness get business => widget.business;

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    if (urlString.isEmpty) {
      AppSnackBar.show(context, message: 'Link is not available', type: SnackBarType.error);
      return;
    }
    String formattedUrl = urlString.trim();
    if (!formattedUrl.startsWith('http://') &&
        !formattedUrl.startsWith('https://') &&
        !formattedUrl.startsWith('tel:') &&
        !formattedUrl.startsWith('mailto:')) {
      formattedUrl = 'https://$formattedUrl';
    }
    final Uri url = Uri.parse(formattedUrl);
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      try {
        await launchUrl(url);
      } catch (err) {
        if (context.mounted) {
          AppSnackBar.show(context, message: 'Could not open link on this device', type: SnackBarType.error);
        }
      }
    }
  }

  void _showInfoSheet(BuildContext context, ThemeData theme, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          maxChildSize: 0.95,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Business Info', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // About
                    if (business.description.isNotEmpty || (business.tagline != null && business.tagline!.isNotEmpty)) ...[
                      _infoCard(
                        isDark,
                        title: 'About',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (business.tagline != null && business.tagline!.isNotEmpty) ...[
                              Text(
                                '"${business.tagline}"',
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (business.description.isNotEmpty)
                              Text(
                                business.description,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  height: 1.45,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Location
                    _infoCard(
                      isDark,
                      title: 'Location',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(
                            Icons.location_on_outlined,
                            'Address',
                            [
                              if (business.plotNo != null && business.plotNo!.isNotEmpty) business.plotNo,
                              if (business.buildingName != null && business.buildingName!.isNotEmpty) business.buildingName,
                              if (business.streetName != null && business.streetName!.isNotEmpty) business.streetName,
                              if (business.address.isNotEmpty) business.address,
                              if (business.landmark != null && business.landmark!.isNotEmpty) 'Near ${business.landmark}',
                              if (business.area != null && business.area!.isNotEmpty) business.area,
                              business.city,
                              business.state,
                              if (business.pincode.isNotEmpty) business.pincode,
                            ].where((e) => e != null && e.isNotEmpty).join(', '),
                            theme,
                          ),
                          if (business.googleMapsUrl != null && business.googleMapsUrl!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _buildDetailRow(Icons.map_outlined, 'Maps', business.googleMapsUrl!, theme,
                                onTap: () => _launchUrl(context, business.googleMapsUrl!)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Contact
                    _infoCard(
                      isDark,
                      title: 'Contact Info',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (business.contactPerson != null && business.contactPerson!.isNotEmpty) ...[
                            _buildDetailRow(Icons.person_outline, 'Contact Person', business.contactPerson!, theme),
                            const Divider(height: 20),
                          ],
                          _buildDetailRow(Icons.phone_outlined, 'Phone', business.phone, theme,
                              onTap: () => _launchUrl(context, 'tel:${business.phone}')),
                          if (business.whatsappNumber != null && business.whatsappNumber!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _buildDetailRow(Icons.chat_bubble_outline_rounded, 'WhatsApp', business.whatsappNumber!, theme,
                                onTap: () => _launchUrl(context, 'https://wa.me/${business.whatsappNumber!.replaceAll(RegExp(r"[^0-9]"), "")}')),
                          ],
                          const Divider(height: 20),
                          _buildDetailRow(Icons.email_outlined, 'Email', business.email, theme,
                              onTap: () => _launchUrl(context, 'mailto:${business.email}')),
                          if (business.websiteUrl != null && business.websiteUrl!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _buildDetailRow(Icons.language_outlined, 'Website', business.websiteUrl!, theme,
                                onTap: () => _launchUrl(context, business.websiteUrl!)),
                          ],
                          if (business.establishedYear != null) ...[
                            const Divider(height: 20),
                            _buildDetailRow(Icons.calendar_today_outlined, 'Established', '${business.establishedYear}', theme),
                          ],
                          if (business.gstNumber != null && business.gstNumber!.isNotEmpty) ...[
                            const Divider(height: 20),
                            _buildDetailRow(Icons.receipt_long_outlined, 'GSTIN', business.gstNumber!, theme),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _infoCard(bool isDark, {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasParking = business.parkingAvailable;
    final tabCount = hasParking ? 3 : 2;

    final homeState = context.read<HomeBloc>().state;
    final List<PostEntity> businessPosts = homeState is HomeLoaded
        ? homeState.posts.where((p) => p.businessId == business.id).toList()
        : <PostEntity>[];
    final businessDeals = homeState is HomeLoaded
        ? homeState.flashDeals.where((d) => d.businessId == business.id).toList()
        : [];

    final coverUrl = business.coverPhoto ??
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80';
    final logoUrl = business.logo ??
        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=400&q=80';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: DefaultTabController(
        length: tabCount,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 25.h,
                pinned: true,
                backgroundColor: theme.scaffoldBackgroundColor,
                leading: Container(
                  margin: EdgeInsets.all(1.5.w),
                  decoration: const BoxDecoration(
                    color: Colors.black38,
                    shape: BoxShape.circle,
                  ),
                  child: const AppBackButton(color: Colors.white),
                ),
                actions: [
                  Container(
                    margin: EdgeInsets.all(1.5.w),
                    decoration: const BoxDecoration(
                      color: Colors.black38,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
                      onPressed: () => _showInfoSheet(context, theme, isDark),
                      tooltip: 'Business Info',
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Cover image
                      CachedNetworkImage(
                        imageUrl: coverUrl,
                        fit: BoxFit.cover,
                      ),
                      // Dark gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.3),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.6),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      // Logo, Name and verified badge at the bottom
                      Positioned(
                        bottom: 16.0,
                        left: 16.0,
                        right: 16.0,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 36,
                                backgroundColor: theme.colorScheme.surface,
                                backgroundImage: CachedNetworkImageProvider(logoUrl),
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          business.name,
                                          style: theme.textTheme.headlineSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 17.5.sp,
                                            letterSpacing: -0.5,
                                            shadows: const [
                                              Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 1))
                                            ],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (business.isVerified) ...[
                                        const SizedBox(width: 6.0),
                                        Icon(Icons.verified_rounded, color: AppColors.accentYellow, size: 15.sp),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    business.category,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w500,
                                      shadows: const [
                                        Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 1))
                                      ],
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
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bio & description
                      if (business.description.isNotEmpty) ...[
                        Text(
                          business.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5.sp,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12.0),
                      ],
                      // Info indicators
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded, size: 14.sp, color: theme.colorScheme.primary),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              [
                                if (business.area != null && business.area!.isNotEmpty) business.area,
                                business.city,
                              ].where((element) => element != null && element.isNotEmpty).join(', '),
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (business.phone.isNotEmpty) ...[
                        const SizedBox(height: 8.0),
                        Row(
                          children: [
                            Icon(Icons.phone_rounded, size: 14.sp, color: theme.colorScheme.primary),
                            const SizedBox(width: 8.0),
                            Text(
                              business.phone,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 16.0),

                      // Profile Actions
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF7C3AED), Color(0xFF9F67FF)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    if (business.googleMapsUrl != null && business.googleMapsUrl!.isNotEmpty) {
                                      _launchUrl(context, business.googleMapsUrl!);
                                    } else {
                                      AppSnackBar.show(context, message: 'Navigate map link is not available', type: SnackBarType.error);
                                    }
                                  },
                                  icon: const Icon(Icons.navigation_rounded, size: 16, color: Colors.white),
                                  label: const Text(
                                    'Navigate',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          if (business.phone.isNotEmpty) ...[
                            _buildActionButton(
                              icon: CupertinoIcons.phone,
                              onTap: () => _launchUrl(context, 'tel:${business.phone}'),
                              theme: theme,
                              isDark: isDark,
                            ),
                            const SizedBox(width: 8.0),
                          ],
                          _buildActionButton(
                            icon: CupertinoIcons.share,
                            onTap: () {
                              final shareText = '${business.name} - ${business.tagline ?? ""}\nPhone: ${business.phone}\nAddress: ${business.address}';
                              Clipboard.setData(ClipboardData(text: shareText));
                              AppSnackBar.show(context, message: 'Business details copied to clipboard!', type: SnackBarType.success);
                            },
                            theme: theme,
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8.0),
                          _buildActionButton(
                            icon: CupertinoIcons.bookmark,
                            onTap: () {
                              AppSnackBar.show(context, message: 'Saved to Bookmarks', type: SnackBarType.success);
                            },
                            theme: theme,
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverPersistentHeaderDelegate(
                  child: _buildSegmentedTabBar(context, theme, isDark),
                  backgroundColor: theme.scaffoldBackgroundColor,
                  height: 64.0,
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              // Grid of Posts (Modern Photo Gallery)
              businessPosts.isEmpty
                  ? _buildEmptyState(theme, 'No posts published yet', Icons.photo_library_outlined)
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8.0,
                        mainAxisSpacing: 8.0,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: businessPosts.length,
                      itemBuilder: (context, index) {
                        final post = businessPosts[index];
                        final postImg = post.image ?? '';
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfilePostsFeedScreen(
                                  posts: businessPosts,
                                  initialIndex: index,
                                  title: "${business.name}'s Posts",
                                ),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: CachedNetworkImage(
                              imageUrl: postImg.isNotEmpty ? postImg : logoUrl,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Container(
                                color: theme.colorScheme.surfaceContainerHighest,
                                alignment: Alignment.center,
                                child: Icon(Icons.storefront_rounded, color: theme.colorScheme.primary),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

              // Flash Deals Tab (Premium Cards)
              businessDeals.isEmpty
                  ? _buildEmptyState(theme, 'No active flash deals', Icons.bolt_rounded)
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: businessDeals.length,
                      itemBuilder: (context, index) {
                        final deal = businessDeals[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.0),
                            side: BorderSide(
                              color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E7EB),
                              width: 1.0,
                            ),
                          ),
                          child: InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => _FlashDealDetailSheet(
                                  deal: deal,
                                  logoUrl: logoUrl,
                                  businessName: business.name,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (deal.image.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
                                    child: CachedNetworkImage(
                                      imageUrl: deal.image,
                                      height: 18.h,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        deal.offer,
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.sp,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      if (deal.timeRemaining.isNotEmpty) ...[
                                        const SizedBox(height: 6.0),
                                        Row(
                                          children: [
                                            const Icon(Icons.timer_outlined, size: 14, color: Colors.redAccent),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              deal.timeRemaining,
                                              style: TextStyle(
                                                color: Colors.redAccent,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              
              // Parking Tab (shown only when store has parking)
              if (hasParking) _buildParkingTab(theme, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24.sp, color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
          const SizedBox(height: 12.0),
          Text(
            message,
            style: TextStyle(
              fontSize: 13.5.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParkingTab(ThemeData theme, bool isDark) {
    final totalSlots = business.parkingSlots ?? 0;
    final valetSlots = business.valetCapacity ?? 0;

    // Simulate slot states: 60% available, 25% reserved, 15% occupied (extra)
    final available = (totalSlots * 0.6).floor();
    final reserved = (totalSlots * 0.25).floor();
    final occupied = totalSlots - available - reserved;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Legend
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E7EB)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _legendChip(Colors.green[600]!, 'Available', available),
                _legendChip(Colors.amber[600]!, 'Reserved', reserved),
                _legendChip(Colors.red[600]!, 'Occupied', occupied),
              ],
            ),
          ),

          // Self parking grid
          if (totalSlots > 0) ...[
            Row(
              children: [
                Icon(Icons.local_parking_rounded, size: 16.sp, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Self Parking  ·  $totalSlots slots',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 13.sp),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSlotGrid(totalSlots, available, reserved, isDark),
            const SizedBox(height: 20),
          ],

          // Valet section
          if (business.valetParkingAvailable && valetSlots > 0) ...[
            Row(
              children: [
                Icon(Icons.room_service_outlined, size: 16.sp, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Valet Parking  ·  Capacity: $valetSlots',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 13.sp),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSlotGrid(valetSlots, (valetSlots * 0.7).floor(), (valetSlots * 0.2).floor(), isDark, isValet: true),
          ],
        ],
      ),
    );
  }

  Widget _buildSlotGrid(int total, int available, int reserved, bool isDark, {bool isValet = false}) {
    final cols = total <= 10 ? 5 : (total <= 25 ? 6 : 7);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 1.1,
      ),
      itemCount: total,
      itemBuilder: (context, i) {
        final Color slotColor;
        if (i < available) {
          slotColor = Colors.green[600]!;
        } else if (i < available + reserved) {
          slotColor = Colors.amber[600]!;
        } else {
          slotColor = Colors.red[600]!;
        }
        return Container(
          decoration: BoxDecoration(
            color: slotColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: slotColor, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isValet ? Icons.room_service_rounded : Icons.directions_car_rounded,
                color: slotColor,
                size: 13.sp,
              ),
              const SizedBox(height: 2),
              Text(
                '${i + 1}',
                style: TextStyle(fontSize: 8.5.sp, fontWeight: FontWeight.bold, color: slotColor),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _legendChip(Color color, String label, int count) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ($count)',
          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSegmentedTabBar(BuildContext context, ThemeData theme, bool isDark) {
    final hasParking = business.parkingAvailable;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: TabBar(
        labelPadding: const EdgeInsets.symmetric(horizontal: 2.0),
        labelColor: isDark ? Colors.black : Colors.white,
        unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelStyle: const TextStyle(fontSize: 13.0, fontWeight: FontWeight.bold),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.grid_on_rounded, size: 14.sp),
                const SizedBox(width: 4),
                const Text('Posts'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bolt_rounded, size: 14.sp),
                const SizedBox(width: 4),
                const Text('Deals'),
              ],
            ),
          ),
          if (hasParking)
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_parking_rounded, size: 14.sp),
                  const SizedBox(width: 4),
                  const Text('Parking'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String title,
    String value,
    ThemeData theme, {
    VoidCallback? onTap,
  }) {
    final Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 14.sp, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: onTap != null ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                  decoration: onTap != null ? TextDecoration.underline : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: content,
        ),
      );
    }
    return content;
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262626) : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : Colors.grey[300]!,
          width: 1.0,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: theme.colorScheme.onSurface, size: 18),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _SliverPersistentHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final Color backgroundColor;
  final double height;

  _SliverPersistentHeaderDelegate({
    required this.child,
    required this.backgroundColor,
    this.height = 64.0,
  });

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: backgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(_SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.backgroundColor != backgroundColor;
  }
}



class _FlashDealDetailSheet extends StatelessWidget {
  final dynamic deal;
  final String logoUrl;
  final String businessName;

  const _FlashDealDetailSheet({
    required this.deal,
    required this.logoUrl,
    required this.businessName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.sp)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -4))
        ],
      ),
      padding: EdgeInsets.fromLTRB(5.w, 1.5.h, 5.w, MediaQuery.of(context).padding.bottom + 2.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 12.w,
              height: 4.5,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              CircleAvatar(
                radius: 4.8.w,
                backgroundImage: CachedNetworkImageProvider(logoUrl),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  businessName,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.4.h),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(6.sp),
                ),
                child: Text(
                  'FLASH DEAL',
                  style: TextStyle(color: Colors.white, fontSize: 9.sp, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(width: 2.w),
              IconButton(
                icon: Icon(Icons.close_rounded, size: 20.sp),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          if (deal.image != null && deal.image!.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16.sp),
              child: CachedNetworkImage(
                imageUrl: deal.image!,
                width: double.infinity,
                height: 30.h,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 2.h),
          ],
          Text(
            deal.offer,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (deal.timeRemaining.isNotEmpty) ...[
            SizedBox(height: 1.5.h),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 14.sp, color: Colors.redAccent),
                SizedBox(width: 1.5.w),
                Text(
                  'Expires in: ${deal.timeRemaining}',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 1.h),
        ],
      ),
    );
  }
}
