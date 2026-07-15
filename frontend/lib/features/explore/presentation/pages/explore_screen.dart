import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_event.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

/// Unique "Explore" screen — not a copy of Instagram.
/// Uses a Mosaic Brick layout — cards vary in height (tall/short alternating columns)
/// giving a deal-board feel, unique to an offer discovery platform.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategory = 0;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'icon': Icons.apps_rounded},
    {'label': 'Food & Beverage', 'icon': Icons.restaurant_rounded},
    {'label': 'Fashion & Apparel', 'icon': Icons.checkroom_rounded},
    {'label': 'Fitness & Health', 'icon': Icons.fitness_center_rounded},
    {'label': 'Salon & Spa', 'icon': Icons.spa_rounded},
    {'label': 'Retail Shop', 'icon': Icons.storefront_rounded},
    {'label': 'Entertainment', 'icon': Icons.local_play_rounded},
  ];

  List<ListedBusiness> _getFiltered(List<ListedBusiness> businesses) {
    final cat = _categories[_selectedCategory]['label'] as String;
    return businesses.where((b) {
      final matchCat = cat == 'All' ||
          b.category.toLowerCase().contains(cat.split(' ').first.toLowerCase());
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(5.w, 2.h, 5.w, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explore',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 24.sp,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Discover businesses and offers near you',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                      SizedBox(height: 1.5.h),

                      // Search bar
                      Container(
                        height: 5.2.h,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF242424)
                              : const Color(0xFFF0F2F5),
                          borderRadius: BorderRadius.circular(14.sp),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search shops, categories, cities...',
                            hintStyle: TextStyle(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                              fontSize: 13.5.sp,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                              size: 18.sp,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.close_rounded,
                                        size: 16.sp,
                                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 0.8.h),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 1.5.h),

                // ── Category Filter Chips ────────────────────────────────
                SizedBox(
                  height: 4.2.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.only(right: 2.w),
                          padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 0.6.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : (isDark ? const Color(0xFF242424) : const Color(0xFFF0F2F5)),
                            borderRadius: BorderRadius.circular(20.sp),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                cat['icon'] as IconData,
                                size: 13.sp,
                                color: isSelected
                                    ? Colors.white
                                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                cat['label'] as String,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 1.5.h),

                // ── Loading or Content Staggered Grid ──────────────────────────
                Expanded(
                  child: state is HomeLoading
                      ? _buildSkeletonGrid()
                      : state is HomeLoaded
                          ? _buildContentGrid(_getFiltered(state.nearbyBusinesses), isDark, theme)
                          : _buildErrorState(theme),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSkeletonGrid() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 2.5.w,
          mainAxisSpacing: 2.5.w,
          childAspectRatio: 0.8,
        ),
        itemCount: 6,
        itemBuilder: (context, index) => SkeletonLoader(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.sp),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContentGrid(List<ListedBusiness> items, bool isDark, ThemeData theme) {
    if (items.isEmpty) {
      return _buildEmptyState(theme);
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: _MosaicGrid(businesses: items, isDark: isDark),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded,
              size: 28.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
          SizedBox(height: 2.h),
          Text(
            'Failed to load explore data',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
          SizedBox(height: 1.h),
          ElevatedButton(
            onPressed: () => context.read<HomeBloc>().add(LoadHomeData()),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded,
              size: 28.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
          SizedBox(height: 2.h),
          Text(
            'No businesses found',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Try a different category or search term',
            style: TextStyle(
              fontSize: 12.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mosaic Brick Grid — alternates tall/short in two columns.
class _MosaicGrid extends StatelessWidget {
  final List<ListedBusiness> businesses;
  final bool isDark;

  const _MosaicGrid({required this.businesses, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column
              Expanded(
                child: Column(
                  children: _buildColumn(context, 0),
                ),
              ),
              SizedBox(width: 2.5.w),
              // Right column
              Expanded(
                child: Column(
                  children: _buildColumn(context, 1),
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 4.h)),
      ],
    );
  }

  List<Widget> _buildColumn(BuildContext context, int columnIndex) {
    final items = <Widget>[];
    for (int i = columnIndex; i < businesses.length; i += 2) {
      final biz = businesses[i];
      final isTall = (i ~/ 2) % 2 == columnIndex % 2;
      items.add(_MosaicCard(
        business: biz,
        isTall: isTall,
        isDark: isDark,
      ));
      items.add(SizedBox(height: 2.5.w));
    }
    return items;
  }
}

class _MosaicCard extends StatelessWidget {
  final ListedBusiness business;
  final bool isTall;
  final bool isDark;

  const _MosaicCard({
    required this.business,
    required this.isTall,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardHeight = isTall ? 27.h : 18.h;
    final accentColor = theme.colorScheme.primary;

    final imageUrl = business.images.isNotEmpty
        ? business.images.first
        : 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=400&q=80';

    return GestureDetector(
      onTap: () => context.push('/business/profile-detail', extra: business),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.sp),
        child: SizedBox(
          height: cardHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? const Color(0xFF242424) : const Color(0xFFF1F5F9),
                ),
                errorWidget: (context, url, error) => Container(
                  color: accentColor.withValues(alpha: 0.15),
                  child: Icon(Icons.storefront_rounded, color: accentColor, size: 24.sp),
                ),
              ),

              // Gradient overlay
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.8),
                    ],
                    stops: const [0.35, 0.6, 1.0],
                  ),
                ),
              ),

              // Badge top-left (Category)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.35.h),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(6.sp),
                  ),
                  child: Text(
                    business.category,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),

              // City top-right
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 1.8.w, vertical: 0.3.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(6.sp),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on_rounded, size: 9.sp, color: Colors.white70),
                      SizedBox(width: 0.5.w),
                      Text(
                        business.city,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom content
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      business.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        shadows: const [Shadow(color: Colors.black38, blurRadius: 4)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isTall && business.description.isNotEmpty) ...[
                      SizedBox(height: 0.4.h),
                      Text(
                        business.description,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w500,
                          shadows: const [Shadow(color: Colors.black26, blurRadius: 4)],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
