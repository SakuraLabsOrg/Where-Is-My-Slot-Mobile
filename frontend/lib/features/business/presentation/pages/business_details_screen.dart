import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../../../parking/presentation/widgets/business_parking_tab.dart';
import '../widgets/details/business_detail_header.dart';
import '../widgets/details/business_quick_action_grid.dart';
import '../widgets/details/business_offers_tab.dart';
import '../widgets/details/business_about_tab.dart';
import '../widgets/details/business_sticky_bottom_bar.dart';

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
  int _selectedTabIndex = 0; // 0: Deals, 1: About, 2: Parking

  ListedBusiness get business => widget.business;

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString.startsWith('http') ? urlString : 'https://$urlString');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(context, message: 'Could not open link', type: SnackBarType.error);
      }
    }
  }

  VoidCallback? _getNavigateCallback(BuildContext context) {
    final lat = business.latitude;
    final lng = business.longitude;
    final mapsUrl = business.googleMapsUrl;
    final hasCoords = lat != 0.0 && lng != 0.0;
    final hasUrl = mapsUrl != null && mapsUrl.trim().isNotEmpty;
    if (!hasCoords && !hasUrl) return null;

    final target = hasCoords
        ? 'https://www.google.com/maps/search/?api=1&query=$lat,$lng'
        : mapsUrl!;
    return () => _launchUrl(context, target);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final homeState = context.read<HomeBloc>().state;
    final List<PostEntity> businessPosts = homeState is HomeLoaded
        ? homeState.posts.where((p) => p.businessId == business.id).toList()
        : <PostEntity>[];
    final businessDeals = homeState is HomeLoaded
        ? homeState.flashDeals.where((d) => d.businessId == business.id).toList()
        : [];

    final onNavigate = _getNavigateCallback(context);
    final dealsTabCount = businessDeals.isNotEmpty ? businessDeals.length : businessPosts.length;
    const bool hasParking = true; // Parking capability enabled for business

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: BusinessStickyBottomBar(
        onNavigate: onNavigate,
        timings: business.timings,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            BusinessDetailHeader(
              name: business.name,
              category: business.category,
              coverPhoto: business.coverPhoto,
              logo: business.logo,
              isVerified: business.isVerified,
              location: [business.city, business.state].where((s) => s.isNotEmpty).join(', '),
              timings: business.timings,
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BusinessQuickActionGrid(
                    onNavigate: onNavigate,
                    onCall: () => _launchUrl(context, 'tel:${business.phone}'),
                    onShare: () => AppSnackBar.show(context, message: 'Share link copied!'),
                    onSave: () => AppSnackBar.show(context, message: 'Saved to Bookmarks!'),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<int>(
                        groupValue: _selectedTabIndex,
                        thumbColor: AppColors.primary,
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.05),
                        children: {
                          0: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Text(
                              'Deals ($dealsTabCount)',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: _selectedTabIndex == 0
                                    ? Colors.black
                                    : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                              ),
                            ),
                          ),
                          1: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Text(
                              'About',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: _selectedTabIndex == 1
                                    ? Colors.black
                                    : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                              ),
                            ),
                          ),
                          if (hasParking)
                            2: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Text(
                                'Parking',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedTabIndex == 2
                                      ? Colors.black
                                      : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                                ),
                              ),
                            ),
                        },
                        onValueChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedTabIndex = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ];
        },
        body: IndexedStack(
          index: _selectedTabIndex,
          children: [
            BusinessOffersTab(
              offers: businessDeals,
              posts: businessPosts,
              businessName: business.name,
            ),
            BusinessAboutTab(
              business: business,
            ),
            if (hasParking)
              BusinessParkingTab(
                businessId: business.id,
                businessName: business.name,
              ),
          ],
        ),
      ),
    );
  }
}
