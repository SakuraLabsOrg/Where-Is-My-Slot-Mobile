import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../location/presentation/bloc/location_bloc.dart';
import '../../../location/presentation/bloc/location_state.dart';
import '../../domain/entities/parking_entity.dart';
import '../bloc/parking_bloc.dart';
import '../bloc/parking_event.dart';
import '../bloc/parking_state.dart';
import '../widgets/parking_card.dart';

class ParkingListScreen extends StatefulWidget {
  const ParkingListScreen({super.key});

  @override
  State<ParkingListScreen> createState() => _ParkingListScreenState();
}

class _ParkingListScreenState extends State<ParkingListScreen> {
  late ParkingBloc _parkingBloc;
  bool _isMapView = false;
  String _searchQuery = '';
  final Set<String> _selectedFilters = {};

  final List<String> _filters = ['Free', 'Paid', 'Covered', 'Indoor', 'EV Charging'];

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>();
    _loadParking();
  }

  void _loadParking() {
    final locationState = context.read<LocationBloc>().state;
    final city = locationState is LocationLoadSuccess ? locationState.location.cityName : 'Bengaluru';
    _parkingBloc.add(ParkingAreasLoadRequested(city));
  }

  List<ParkingAreaEntity> _filterAreas(List<ParkingAreaEntity> areas) {
    return areas.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.shopName.toLowerCase().contains(_searchQuery.toLowerCase());
      
      if (!matchesSearch) return false;

      if (_selectedFilters.isEmpty) return true;

      bool matchesFilters = true;
      if (_selectedFilters.contains('Free') && p.entryFee > 0.0) matchesFilters = false;
      if (_selectedFilters.contains('Paid') && p.entryFee == 0.0) matchesFilters = false;
      if (_selectedFilters.contains('Covered') && !p.isCovered) matchesFilters = false;
      if (_selectedFilters.contains('Indoor') && !p.isIndoor) matchesFilters = false;
      // EV check looks at slot configs
      if (_selectedFilters.contains('EV Charging')) {
        final hasEv = p.floors.any((f) => f.sections.any((s) => s.slots.any((sl) => sl.vehicleType == ParkingVehicleType.ev)));
        if (!hasEv) matchesFilters = false;
      }
      return matchesFilters;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Parking Finder', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: Icon(_isMapView ? Icons.view_list_rounded : Icons.map_rounded),
              onPressed: () => setState(() => _isMapView = !_isMapView),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildSearchAndFilters(theme, isDark),
            Expanded(
              child: BlocBuilder<ParkingBloc, ParkingState>(
                builder: (context, state) {
                  if (state is ParkingLoadInProgress) {
                    return ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      itemCount: 3,
                      itemBuilder: (context, idx) => SkeletonLoader.buildFeedCardSkeleton(context),
                    );
                  }
                  if (state is ParkingLoadFailure) {
                    return Center(child: Text(state.errorMessage));
                  }
                  if (state is ParkingAreasLoadSuccess) {
                    final filtered = _filterAreas(state.areas);
                    if (filtered.isEmpty) {
                      return const Center(child: Text('No parking areas match the criteria.'));
                    }
                    return _isMapView ? _buildMapView(filtered) : _buildListView(filtered);
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(ThemeData theme, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Column(
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search parking by store or area...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? const Color(0xFF242424) : const Color(0xFFF1F5F9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.sp), borderSide: BorderSide.none),
            ),
          ),
          SizedBox(height: 1.5.h),
          SizedBox(
            height: 4.2.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (context, idx) {
                final filter = _filters[idx];
                final isSelected = _selectedFilters.contains(filter);
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(filter, style: TextStyle(fontSize: 12.sp, color: isSelected ? Colors.black : theme.colorScheme.onSurface)),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedFilters.add(filter);
                        } else {
                          _selectedFilters.remove(filter);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<ParkingAreaEntity> areas) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      itemCount: areas.length,
      itemBuilder: (context, idx) => ParkingCard(parking: areas[idx]),
    );
  }

  Widget _buildMapView(List<ParkingAreaEntity> areas) {
    return _buildFallbackMap(context, areas);
  }

  Widget _buildFallbackMap(BuildContext context, List<ParkingAreaEntity> areas) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      color: isDark ? const Color(0xFF121214) : const Color(0xFFF8FAFC),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            painter: _FallbackMapGridPainter(isDark: isDark),
            child: Container(),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.map_outlined,
                size: 28.sp,
                color: isDark ? Colors.white30 : Colors.black26,
              ),
              SizedBox(height: 1.5.h),
              Text(
                'Parking Map Grid (Deferred to Future Release)',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black54,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Showing ${areas.length} parking locations nearby:',
                style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 1.h),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: areas.map((p) => Chip(
                  avatar: const Icon(Icons.local_parking, size: 16),
                  label: Text('${p.name} (${p.availableSlotsCount} slots)'),
                )).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FallbackMapGridPainter extends CustomPainter {
  final bool isDark;
  _FallbackMapGridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03)
      ..strokeWidth = 1.0;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
