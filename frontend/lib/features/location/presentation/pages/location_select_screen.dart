import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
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
  double _selectedLat = 12.9716; // Default Bengaluru
  double _selectedLng = 77.5946;
  final TextEditingController _searchController = TextEditingController();
  bool _isLocating = false;

  final Debouncer _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 600));
  List<dynamic> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
  }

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
        // Show resolved city name in search field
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
          _buildFallbackMap(theme, isDark),
          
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
    // TODO: In the future, fetch these dynamic "most searched cities" from a database table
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
              
              // Stage coordinates & show city in field — confirm only happens on button press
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
          backgroundColor: theme.colorScheme.primary,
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
              gradient: theme.brightness == Brightness.light
                  ? const LinearGradient(colors: [Color(0xFFFACC15), Color(0xFFEAB308)])
                  : null,
              color: theme.brightness == Brightness.dark ? theme.colorScheme.primary : null,
              borderRadius: BorderRadius.circular(15.sp),
            ),
            child: ElevatedButton(
              onPressed: _isLocating ? null : _confirmLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.sp)),
              ),
              child: const Text('Confirm Location', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackMap(ThemeData theme, bool isDark) {
    return GestureDetector(
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          final localPos = details.localPosition;
          final pctX = localPos.dx / box.size.width;
          final pctY = localPos.dy / box.size.height;
          final newLat = 12.9716 + (0.5 - pctY) * 0.05;
          final newLng = 77.5946 + (pctX - 0.5) * 0.05;
          _updateMarker(newLat, newLng);
        }
      },
      child: Container(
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
                  size: 30.sp,
                  color: isDark ? Colors.white30 : Colors.black26,
                ),
                SizedBox(height: 1.5.h),
                Text(
                  'Interactive Map Grid (Deferred to Future Release)',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Tap anywhere to update marker position',
                  style: TextStyle(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.location_on,
              color: theme.colorScheme.primary,
              size: 24.sp,
            ),
          ],
        ),
      ),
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
