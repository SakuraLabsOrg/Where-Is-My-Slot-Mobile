import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_empty_state.dart';
import '../../../../core/presentation/widgets/app_shimmer.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../location/presentation/bloc/location_bloc.dart';
import '../../../location/presentation/bloc/location_state.dart';
import '../../../onboarding/data/repositories/business_repository.dart';
import '../widgets/explore_header.dart';
import '../widgets/explore_search_bar.dart';
import '../widgets/explore_categories_section.dart';
import '../widgets/explore_trending_section.dart';
import '../widgets/explore_recommended_section.dart';
import '../widgets/explore_flash_offers_section.dart';
import '../widgets/explore_continue_discovery_feed.dart';
import '../widgets/explore_filter_bottom_sheet.dart';

/// ExploreScreen provides the 2026 flagship local business discovery hub
/// with category chips, trending carousels, flash deals, and dynamic discovery feeds.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  List<ListedBusiness> _getFiltered(List<ListedBusiness> businesses) {
    final catLabel = ExploreCategoriesSection.categories[_selectedCategoryIndex].label;
    return businesses.where((b) {
      final matchCat = catLabel == 'All' ||
          b.category.toLowerCase().contains(catLabel.toLowerCase());
      final matchSearch = _searchQuery.isEmpty ||
          b.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.city.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchCat && matchSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locationState = context.watch<LocationBloc>().state;
    final activeCity = locationState is LocationLoadSuccess
        ? locationState.location.cityName
        : 'Bengaluru';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            final List<ListedBusiness> allBusinesses = state is HomeLoaded
                ? state.nearbyBusinesses
                : <ListedBusiness>[];

            final filteredList = _getFiltered(allBusinesses);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExploreHeader(
                        location: activeCity,
                        onLocationTap: () => context.push('/location-select'),
                      ),
                      ExploreSearchBar(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        onClear: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        onFilterTap: () => ExploreFilterBottomSheet.show(context),
                      ),
                      ExploreCategoriesSection(
                        selectedIndex: _selectedCategoryIndex,
                        onCategorySelected: (idx) => setState(() => _selectedCategoryIndex = idx),
                      ),
                    ],
                  ),
                ),

                if (state is HomeLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: AppShimmer.card(height: 200),
                    ),
                  )
                else if (_searchQuery.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Text(
                        'Search Results (${filteredList.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: filteredList.isEmpty
                        ? const AppEmptyState(
                            title: 'No Matching Businesses',
                            description: 'Try adjusting your search terms or expanding your filters.',
                          )
                        : ExploreContinueDiscoveryFeed(businesses: filteredList),
                  ),
                ] else ...[
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExploreTrendingSection(businesses: allBusinesses),
                        const ExploreFlashOffersSection(),
                        ExploreRecommendedSection(businesses: allBusinesses),
                        ExploreContinueDiscoveryFeed(businesses: filteredList),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
