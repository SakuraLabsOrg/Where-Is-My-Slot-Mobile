import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';

/// Unique "Explore" screen — not a copy of Instagram.
/// Uses a Mosaic Brick layout — cards vary in height (tall/short alternating columns)
/// giving a deal-board feel, unique to an offer discovery platform.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategory = 0;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'icon': Icons.apps_rounded},
    {'label': 'Food', 'icon': Icons.restaurant_rounded},
    {'label': 'Fashion', 'icon': Icons.checkroom_rounded},
    {'label': 'Fitness', 'icon': Icons.fitness_center_rounded},
    {'label': 'Beauty', 'icon': Icons.spa_rounded},
    {'label': 'Tech', 'icon': Icons.devices_rounded},
    {'label': 'Travel', 'icon': Icons.flight_rounded},
    {'label': 'Coffee', 'icon': Icons.coffee_rounded},
  ];

  // Mosaic offer data — alternates between tall and short cards per column
  final List<Map<String, dynamic>> _offers = [
    {
      'business': 'Nike Official',
      'offer': 'Air Jordan 1 High OG',
      'badge': 'NEW DROP',
      'discount': '30% OFF',
      'dist': '320m',
      'image': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=400&q=80',
      'category': 'Fashion',
      'isTall': true,
      'color': const Color(0xFF7C3AED),
    },
    {
      'business': 'Truffles',
      'offer': 'Free Fries with any Burger',
      'badge': 'HOT DEAL',
      'discount': 'FREE',
      'dist': '800m',
      'image': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80',
      'category': 'Food',
      'isTall': false,
      'color': const Color(0xFFEF4444),
    },
    {
      'business': 'Starbucks',
      'offer': '50% Off Caramel Macchiato',
      'badge': 'SLOT DEAL',
      'discount': '50% OFF',
      'dist': '1.2km',
      'image': 'https://images.unsplash.com/photo-1541167760496-1628856ab772?auto=format&fit=crop&w=400&q=80',
      'category': 'Coffee',
      'isTall': false,
      'color': const Color(0xFF22C55E),
    },
    {
      'business': 'Cult Fit',
      'offer': 'Free Trial Workout Session',
      'badge': 'LIMITED',
      'discount': 'FREE',
      'dist': '500m',
      'image': 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=400&q=80',
      'category': 'Fitness',
      'isTall': true,
      'color': const Color(0xFF3B82F6),
    },
    {
      'business': 'Zara',
      'offer': 'End of Season Sale',
      'badge': 'TRENDING',
      'discount': '40% OFF',
      'dist': '2km',
      'image': 'https://images.unsplash.com/photo-1445205170230-053b83016050?auto=format&fit=crop&w=400&q=80',
      'category': 'Fashion',
      'isTall': true,
      'color': const Color(0xFFFACC15),
    },
    {
      'business': 'Pizza Hut',
      'offer': 'Buy 1 Get 1 Large Pizza',
      'badge': 'BOGO',
      'discount': 'B1G1',
      'dist': '1.4km',
      'image': 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=400&q=80',
      'category': 'Food',
      'isTall': false,
      'color': const Color(0xFFEF4444),
    },
    {
      'business': 'Puma',
      'offer': 'Flat 30% Off Running Shoes',
      'badge': 'FLASH',
      'discount': '30% OFF',
      'dist': '600m',
      'image': 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?auto=format&fit=crop&w=400&q=80',
      'category': 'Fashion',
      'isTall': false,
      'color': const Color(0xFF7C3AED),
    },
    {
      'business': 'Forest Essentials',
      'offer': 'Free Gift on Orders ₹999+',
      'badge': 'GIFT',
      'discount': 'FREE',
      'dist': '1.8km',
      'image': 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=400&q=80',
      'category': 'Beauty',
      'isTall': true,
      'color': const Color(0xFF22C55E),
    },
  ];

  List<Map<String, dynamic>> get _filtered {
    final cat = _categories[_selectedCategory]['label'] as String;
    return _offers.where((o) {
      final matchCat = cat == 'All' || o['category'] == cat;
      final matchSearch = _searchQuery.isEmpty ||
          (o['business'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (o['offer'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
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
        child: Column(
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
                    'Discover deals near you',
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
                        hintText: 'Search offers, shops, deals...',
                        hintStyle: TextStyle(
                          color:
                              theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          fontSize: 13.5.sp,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                          size: 18.sp,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close_rounded,
                                    size: 16.sp,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5)),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0.8.h),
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
                      padding: EdgeInsets.symmetric(
                          horizontal: 3.5.w, vertical: 0.6.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : (isDark
                                ? const Color(0xFF242424)
                                : const Color(0xFFF0F2F5)),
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
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            cat['label'] as String,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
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

            // ── Mosaic Brick Grid ────────────────────────────────────
            Expanded(
              child: _filtered.isEmpty
                  ? _buildEmptyState(theme)
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: _MosaicGrid(offers: _filtered, isDark: isDark),
                    ),
            ),
          ],
        ),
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
            'No offers found',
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
/// Left column: tall card → short card → tall → …
/// Right column: short card → tall card → short → …
/// This creates a unique staggered deal-board look.
class _MosaicGrid extends StatelessWidget {
  final List<Map<String, dynamic>> offers;
  final bool isDark;

  const _MosaicGrid({required this.offers, required this.isDark});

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
              // Right column (offset — starts with opposite size)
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
    for (int i = columnIndex; i < offers.length; i += 2) {
      final offer = offers[i];
      // Alternate tall/short per card position in column
      final isTall = (i ~/ 2) % 2 == columnIndex % 2;
      items.add(_MosaicCard(
        offer: offer,
        isTall: isTall,
      ));
      items.add(SizedBox(height: 2.5.w));
    }
    return items;
  }
}

class _MosaicCard extends StatelessWidget {
  final Map<String, dynamic> offer;
  final bool isTall;

  const _MosaicCard({
    required this.offer,
    required this.isTall,
  });

  @override
  Widget build(BuildContext context) {
    final cardHeight = isTall ? 27.h : 18.h;
    final accentColor = offer['color'] as Color;

    return GestureDetector(
      onTap: () => context.push('/offer-detail'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.sp),
        child: SizedBox(
          height: cardHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              Image.network(
                offer['image'] as String,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: accentColor.withValues(alpha: 0.3),
                ),
              ),

              // Gradient overlay — bottom-heavy for text legibility
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.75),
                    ],
                    stops: const [0.35, 0.6, 1.0],
                  ),
                ),
              ),

              // Badge top-left
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 2.w, vertical: 0.35.h),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(6.sp),
                  ),
                  child: Text(
                    offer['badge'] as String,
                    style: TextStyle(
                      color: _badgeTextColor(accentColor),
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),

              // Distance top-right
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 1.8.w, vertical: 0.3.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(6.sp),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on_rounded,
                          size: 9.sp, color: Colors.white70),
                      SizedBox(width: 0.5.w),
                      Text(
                        offer['dist'] as String,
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

              // Bottom: business + offer text + discount pill
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Discount pill
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.25.h),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(5.sp),
                      ),
                      child: Text(
                        offer['discount'] as String,
                        style: TextStyle(
                          color: _badgeTextColor(accentColor),
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(height: 0.4.h),
                    Text(
                      offer['business'] as String,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                        shadows: const [
                          Shadow(color: Colors.black38, blurRadius: 4)
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isTall) ...[
                      Text(
                        offer['offer'] as String,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w500,
                          shadows: const [
                            Shadow(color: Colors.black26, blurRadius: 4)
                          ],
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

  Color _badgeTextColor(Color bg) {
    final luminance = bg.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
