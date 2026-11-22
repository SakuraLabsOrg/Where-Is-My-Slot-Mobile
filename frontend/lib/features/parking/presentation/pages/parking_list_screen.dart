import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../location/presentation/bloc/location_bloc.dart';
import '../../../location/presentation/bloc/location_state.dart';
import '../../domain/entities/parking_entity.dart';
import '../bloc/parking_bloc.dart';
import '../bloc/parking_event.dart';
import '../bloc/parking_state.dart';
import '../widgets/parking_header.dart';
import '../widgets/parking_search_bar.dart';
import '../widgets/parking_hero_carousel.dart';
import '../widgets/parking_card.dart';
import '../widgets/parking_filter_bottom_sheet.dart';

class ParkingListScreen extends StatefulWidget {
  const ParkingListScreen({super.key});

  @override
  State<ParkingListScreen> createState() => _ParkingListScreenState();
}

class _ParkingListScreenState extends State<ParkingListScreen> {
  late ParkingBloc _parkingBloc;
  final TextEditingController _searchController = TextEditingController();
  bool _isMapView = false;
  String _searchQuery = '';
  final Set<String> _selectedFilters = {};

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>();
    _loadParking();
  }

  @override
  void dispose() {
    _parkingBloc.close();
    _searchController.dispose();
    super.dispose();
  }

  void _loadParking() {
    final locationState = context.read<LocationBloc>().state;
    final city = locationState is LocationLoadSuccess ? locationState.location.cityName : 'Bengaluru';
    _parkingBloc.add(ParkingAreasLoadRequested(city));
  }

  List<ParkingAreaEntity> _filterAreas(List<ParkingAreaEntity> areas) {
    return areas.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.shopName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.city.toLowerCase().contains(_searchQuery.toLowerCase());

      if (!matchesSearch) return false;
      if (_selectedFilters.isEmpty) return true;

      bool matches = true;
      if (_selectedFilters.contains('Free') && p.entryFee > 0.0) matches = false;
      if (_selectedFilters.contains('Paid') && p.entryFee == 0.0) matches = false;
      if (_selectedFilters.contains('Covered') && !p.isCovered) matches = false;
      if (_selectedFilters.contains('Indoor') && !p.isIndoor) matches = false;
      return matches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final locationState = context.watch<LocationBloc>().state;
    final activeCity = locationState is LocationLoadSuccess
        ? locationState.location.cityName
        : 'Bengaluru';

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<ParkingBloc, ParkingState>(
            builder: (context, state) {
              final List<ParkingAreaEntity> areas = state is ParkingAreasLoadSuccess ? state.areas : [];
              final filtered = _filterAreas(areas);

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ParkingHeader(
                          locationName: activeCity,
                          totalLocations: areas.length,
                          isMapView: _isMapView,
                          onToggleView: () => setState(() => _isMapView = !_isMapView),
                        ),
                        ParkingSearchBar(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          selectedFilters: _selectedFilters,
                          onFilterToggled: (filter) {
                            setState(() {
                              if (_selectedFilters.contains(filter)) {
                                _selectedFilters.remove(filter);
                              } else {
                                _selectedFilters.add(filter);
                              }
                            });
                          },
                          onFilterSheetTap: () => ParkingFilterBottomSheet.show(context),
                        ),
                      ],
                    ),
                  ),

                  if (state is ParkingLoadInProgress)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: SkeletonLoader.buildFeedCardSkeleton(context),
                      ),
                    )
                  else if (state is ParkingLoadFailure)
                    SliverToBoxAdapter(
                      child: Center(child: Text(state.errorMessage)),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: ParkingHeroCarousel(areas: areas),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Text(
                          'All Nearby Parking (${filtered.length})',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => ParkingCard(parking: filtered[index]),
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
