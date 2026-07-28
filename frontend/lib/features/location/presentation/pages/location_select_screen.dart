import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/services/location_service.dart';
import '../bloc/location_bloc.dart';
import '../bloc/location_event.dart';

class LocationSelectScreen extends StatefulWidget {
  const LocationSelectScreen({super.key});

  @override
  State<LocationSelectScreen> createState() => _LocationSelectScreenState();
}

class _LocationSelectScreenState extends State<LocationSelectScreen> {
  final MapController _mapController = MapController();
  double _selectedLat = 12.9716; // Default Bengaluru
  double _selectedLng = 77.5946;
  final TextEditingController _searchController = TextEditingController();
  bool _isLocating = false;

  final Debouncer _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 600));
  List<dynamic> _searchResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.trim().length >= 3) {
      _searchDebouncer.run(() {
        _performOSMSearch(query);
      });
    } else {
      setState(() => _searchResults = []);
    }
  }

  Future<void> _performOSMSearch(String query) async {
    setState(() => _isSearching = true);
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': '$query, India',
          'format': 'json',
          'limit': 5,
        },
        options: Options(
          headers: {
            'User-Agent': 'WhereIsMySlotMobileApp/1.0',
          },
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        setState(() {
          _searchResults = response.data as List<dynamic>;
        });
      }
    } catch (e) {
      debugPrint('OSM Search error: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _updateMarker(double lat, double lng) {
    setState(() {
      _selectedLat = lat;
      _selectedLng = lng;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mapController.move(LatLng(lat, lng), 15.0);
      }
    });
  }

  Future<void> _searchAddress(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isLocating = true);
    try {
      final geocoding = Geocoding();
      final locations = await geocoding.locationFromAddress(query);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        final city = await getIt<LocationService>().reverseGeocodeCity(loc.latitude, loc.longitude);
        _updateMarker(loc.latitude, loc.longitude);
        if (mounted) {
          AppSnackBar.show(
            context,
            message: 'Updated location to: ${city ?? query}',
            type: SnackBarType.success,
          );
        }
      } else {
        if (mounted) {
          AppSnackBar.show(
            context,
            message: 'No matching locations found.',
            type: SnackBarType.error,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Location not found. Try searching for a city name.',
          type: SnackBarType.error,
        );
      }
    } finally {
      setState(() => _isLocating = false);
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    final service = getIt<LocationService>();
    final isPermitted = await service.checkPermission();
    if (isPermitted) {
      final pos = await service.getCurrentCoordinates();
      if (pos != null) {
        _updateMarker(pos.latitude, pos.longitude);
        final city = await service.reverseGeocodeCity(pos.latitude, pos.longitude);
        if (mounted && city != null) {
          _searchController.text = city;
        }
      }
    }
    setState(() => _isLocating = false);
  }

  void _confirmLocation() async {
    setState(() => _isLocating = true);
    final service = getIt<LocationService>();
    final city = await service.reverseGeocodeCity(_selectedLat, _selectedLng);
    final cityName = city ?? 'Bengaluru';

    if (mounted) {
      context.read<LocationBloc>().add(
        LocationSelectedManual(
          cityName: cityName,
          latitude: _selectedLat,
          longitude: _selectedLng,
        ),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.go('/home')),
      ),
      body: Stack(
        children: [
          _buildInteractiveMap(theme, isDark),

          // Search overlay
          Positioned(
            top: 2.h,
            left: 5.w,
            right: 5.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(theme, isDark),
                _buildSearchResultsOverlay(theme, isDark),
                if (_searchResults.isEmpty) ...[
                  SizedBox(height: 1.2.h),
                  _buildSuggestionsRow(theme, isDark),
                ],
              ],
            ),
          ),

          // Confirm button and action loaders
          Positioned(
            bottom: 4.h,
            left: 6.w,
            right: 6.w,
            child: _buildActionCard(theme, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsRow(ThemeData theme, bool isDark) {
    final suggestions = ['Kochi', 'Bengaluru', 'Mumbai'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: suggestions.map((city) => Padding(
          padding: const EdgeInsets.only(right: 6.0),
          child: ActionChip(
            label: Text(
              city,
              style: TextStyle(
                fontSize: 12.sp,
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: isDark ? const Color(0xFF1E1E20) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.sp)),
            onPressed: () {
              _searchController.text = city;
              _searchAddress(city);
            },
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E20) : Colors.white,
        borderRadius: BorderRadius.circular(15.sp),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(color: theme.colorScheme.onSurface),
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search city, street or zipcode...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _isSearching
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 1.5.h),
        ),
        onSubmitted: (val) {
          _searchAddress(val);
        },
      ),
    );
  }

  Widget _buildSearchResultsOverlay(ThemeData theme, bool isDark) {
    if (_searchResults.isEmpty) return const SizedBox();
    return Container(
      margin: EdgeInsets.only(top: 0.5.h),
      constraints: BoxConstraints(maxHeight: 25.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E20) : Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(vertical: 0.5.h),
        itemCount: _searchResults.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? Colors.white10 : Colors.black12),
        itemBuilder: (context, idx) {
          final item = _searchResults[idx];
          final displayName = item['display_name'] as String? ?? '';
          return ListTile(
            dense: true,
            leading: Icon(Icons.location_on_outlined, size: 16.sp, color: theme.colorScheme.primary),
            title: Text(
              displayName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.sp, color: theme.colorScheme.onSurface),
            ),
            onTap: () {
              final lat = double.tryParse(item['lat'] as String? ?? '') ?? 12.9716;
              final lon = double.tryParse(item['lon'] as String? ?? '') ?? 77.5946;

              final parts = displayName.split(',');
              final cleanCity = parts.isNotEmpty ? parts.first.trim() : displayName;

              _searchController.text = cleanCity;
              _updateMarker(lat, lon);
              setState(() => _searchResults = []);
              FocusScope.of(context).unfocus();
            },
          );
        },
      ),
    );
  }

  Widget _buildActionCard(ThemeData theme, bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: 'gps_fab',
          backgroundColor: AppColors.accentYellow,
          onPressed: _getCurrentLocation,
          child: _isLocating
              ? const _PulsingLocationIcon()
              : const Icon(Icons.my_location, color: Colors.black),
        ),
        SizedBox(height: 2.h),
        SizedBox(
          width: double.infinity,
          height: 6.h,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.accentYellow,
              borderRadius: BorderRadius.circular(15.sp),
            ),
            child: ElevatedButton(
              onPressed: _isLocating ? null : _confirmLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.sp)),
              ),
              child: const Text('Confirm Location', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveMap(ThemeData theme, bool isDark) {
    final centerPoint = LatLng(_selectedLat, _selectedLng);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: centerPoint,
            initialZoom: 14.0,
            onTap: (_, point) {
              _updateMarker(point.latitude, point.longitude);
            },
          ),
          children: [
            TileLayer(
              urlTemplate: ApiConstants.openStreetMapTileUrl,
              userAgentPackageName: 'com.whereismyslot.mobile',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: centerPoint,
                  width: 44,
                  height: 44,
                  child: const Icon(Icons.location_on_rounded, color: Colors.red, size: 40),
                ),
              ],
            ),
          ],
        ),
        // Floating Controls (Zoom In, Zoom Out, Expand)
        Positioned(
          right: 16,
          top: 15.h,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMapControlBtn(
                icon: Icons.add_rounded,
                onTap: () {
                  final currentZoom = _mapController.camera.zoom;
                  _mapController.move(_mapController.camera.center, currentZoom + 1);
                },
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildMapControlBtn(
                icon: Icons.remove_rounded,
                onTap: () {
                  final currentZoom = _mapController.camera.zoom;
                  _mapController.move(_mapController.camera.center, currentZoom - 1);
                },
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildMapControlBtn(
                icon: Icons.fullscreen_rounded,
                onTap: () => _openExpandedMapModal(context, isDark),
                isDark: isDark,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapControlBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E20) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? const Color(0xFF2E2E35) : const Color(0xFFE5E7EB),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 22,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  void _openExpandedMapModal(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (ctx) {
        LatLng tempLocation = LatLng(_selectedLat, _selectedLng);
        final MapController dialogMapController = MapController();

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Scaffold(
              backgroundColor: isDark ? const Color(0xFF181820) : Colors.white,
              appBar: AppBar(
                backgroundColor: isDark ? const Color(0xFF22222B) : Colors.white,
                elevation: 0,
                title: Text(
                  'Full Location Map',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.primaryText,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
                leading: IconButton(
                  icon: Icon(Icons.close_rounded, color: isDark ? Colors.white : AppColors.primaryText),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              body: Stack(
                children: [
                  FlutterMap(
                    mapController: dialogMapController,
                    options: MapOptions(
                      initialCenter: tempLocation,
                      initialZoom: 15.0,
                      onTap: (_, point) {
                        setModalState(() {
                          tempLocation = point;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: ApiConstants.openStreetMapTileUrl,
                        userAgentPackageName: 'com.whereismyslot.mobile',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: tempLocation,
                            width: 44,
                            height: 44,
                            child: const Icon(Icons.location_on_rounded, color: Colors.red, size: 42),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildMapControlBtn(
                          icon: Icons.add_rounded,
                          onTap: () {
                            final zoom = dialogMapController.camera.zoom;
                            dialogMapController.move(dialogMapController.camera.center, zoom + 1);
                          },
                          isDark: isDark,
                        ),
                        const SizedBox(height: 8),
                        _buildMapControlBtn(
                          icon: Icons.remove_rounded,
                          onTap: () {
                            final zoom = dialogMapController.camera.zoom;
                            dialogMapController.move(dialogMapController.camera.center, zoom - 1);
                          },
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 20,
                    right: 20,
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _updateMarker(tempLocation.latitude, tempLocation.longitude);
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('Confirm Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentYellow,
                          foregroundColor: AppColors.primaryText,
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PulsingLocationIcon extends StatefulWidget {
  const _PulsingLocationIcon();

  @override
  State<_PulsingLocationIcon> createState() => _PulsingLocationIconState();
}

class _PulsingLocationIconState extends State<_PulsingLocationIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: const Icon(Icons.location_searching, color: Colors.black),
    );
  }
}
