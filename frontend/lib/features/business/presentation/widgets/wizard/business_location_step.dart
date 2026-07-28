import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/di/dependency_injection.dart';
import '../../../../../core/network/api_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../location/domain/repositories/location_repository.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessLocationStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const BusinessLocationStep({super.key, required this.onNext, required this.onBack});

  @override
  State<BusinessLocationStep> createState() => _BusinessLocationStepState();
}

class _BusinessLocationStepState extends State<BusinessLocationStep> {
  final _formKey = GlobalKey<FormState>();
  final MapController _mapController = MapController();
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _countryController;
  late TextEditingController _pincodeController;
  late TextEditingController _searchController;

  LatLng _currentLocation = const LatLng(12.9716, 77.5946);
  Timer? _debounceTimer;
  List<LocationSearchResult> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;
    _currentLocation = LatLng(state.latitude, state.longitude);
    _addressController = TextEditingController(text: state.address);
    _cityController = TextEditingController(text: state.city);
    _stateController = TextEditingController(text: state.stateName);
    _countryController = TextEditingController(text: state.country.isEmpty ? 'India' : state.country);
    _pincodeController = TextEditingController(text: state.pincode);
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pincodeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _isSearching = true);
      final result = await getIt<LocationRepository>().searchLocations(query);
      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchResults = result.isSuccess ? result.dataOrThrow : [];
        });
      }
    });
  }

  void _selectSearchResult(LocationSearchResult item) {
    setState(() {
      _currentLocation = LatLng(item.latitude, item.longitude);
      _searchResults = [];
      _searchController.clear();
      if (item.address != null && item.address!.isNotEmpty) _addressController.text = item.address!;
      if (item.city != null && item.city!.isNotEmpty) _cityController.text = item.city!;
      if (item.state != null && item.state!.isNotEmpty) _stateController.text = item.state!;
      if (item.country != null && item.country!.isNotEmpty) _countryController.text = item.country!;
      if (item.pincode != null && item.pincode!.isNotEmpty) _pincodeController.text = item.pincode!;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mapController.move(_currentLocation, 15.0);
      }
    });
  }

  Future<void> _reverseGeocode(LatLng position) async {
    final result = await getIt<LocationRepository>().reverseGeocode(position.latitude, position.longitude);
    if (mounted && result.isSuccess) {
      final item = result.dataOrThrow;
      setState(() {
        if (item.address != null && item.address!.isNotEmpty) _addressController.text = item.address!;
        if (item.city != null && item.city!.isNotEmpty) _cityController.text = item.city!;
        if (item.state != null && item.state!.isNotEmpty) _stateController.text = item.state!;
        if (item.country != null && item.country!.isNotEmpty) _countryController.text = item.country!;
        if (item.pincode != null && item.pincode!.isNotEmpty) _pincodeController.text = item.pincode!;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<BusinessWizardBloc>().add(
            BusinessWizardLocationUpdated(
              country: _countryController.text.trim(),
              stateName: _stateController.text.trim(),
              city: _cityController.text.trim(),
              address: _addressController.text.trim(),
              building: '',
              landmark: '',
              area: '',
              pincode: _pincodeController.text.trim(),
              latitude: _currentLocation.latitude,
              longitude: _currentLocation.longitude,
            ),
          );
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentYellow.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.map_rounded, color: AppColors.accentYellow, size: 24),
                    ),
                    SizedBox(width: 3.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step 2: Location Map',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                          ),
                        ),
                        Text(
                          'Pin your store location on OpenStreetMap',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 2.5.h),

                // Search Input
                TextField(
                  controller: _searchController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: _buildInputDecoration('Search address or place...', Icons.search_rounded, isDark).copyWith(
                    suffixIcon: _isSearching
                        ? const UnconstrainedBox(
                            child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : null,
                  ),
                  onChanged: _onSearchChanged,
                ),
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    constraints: const BoxConstraints(maxHeight: 180),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2B2B36) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final item = _searchResults[index];
                        return ListTile(
                          title: Text(
                            item.displayName,
                            maxLines: 2,
                            style: TextStyle(fontSize: 12.sp, color: isDark ? Colors.white : Colors.black87),
                          ),
                          onTap: () => _selectSearchResult(item),
                        );
                      },
                    ),
                  ),
                SizedBox(height: 2.h),

                // Interactive flutter_map OpenStreetMap
                SizedBox(
                  height: 26.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: _currentLocation,
                            initialZoom: 14.0,
                            onTap: (_, point) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  setState(() => _currentLocation = point);
                                  _reverseGeocode(point);
                                }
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
                                  point: _currentLocation,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(Icons.location_on_rounded, color: Colors.red, size: 36),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Floating Controls (Zoom In, Zoom Out, Expand, My Location)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildMapBtn(
                                icon: Icons.add_rounded,
                                onTap: () {
                                  final zoom = _mapController.camera.zoom;
                                  _mapController.move(_mapController.camera.center, zoom + 1);
                                },
                                isDark: isDark,
                              ),
                              const SizedBox(height: 6),
                              _buildMapBtn(
                                icon: Icons.remove_rounded,
                                onTap: () {
                                  final zoom = _mapController.camera.zoom;
                                  _mapController.move(_mapController.camera.center, zoom - 1);
                                },
                                isDark: isDark,
                              ),
                              const SizedBox(height: 6),
                              _buildMapBtn(
                                icon: Icons.fullscreen_rounded,
                                onTap: () => _showExpandedMapModal(context, isDark),
                                isDark: isDark,
                              ),
                              const SizedBox(height: 6),
                              _buildMapBtn(
                                icon: Icons.my_location_rounded,
                                onTap: () => _reverseGeocode(_currentLocation),
                                isDark: isDark,
                                isAccent: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 2.5.h),

                // Form Card Container
                Container(
                  padding: EdgeInsets.all(5.w),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Street Address *', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _addressController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration('e.g. 123 MG Road, Koramangala', Icons.home_work_rounded, isDark),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Street address is required' : null,
                      ),
                      SizedBox(height: 2.h),

                      _buildFieldLabel('City *', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _cityController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration('e.g. Bengaluru', Icons.location_city_rounded, isDark),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'City is required' : null,
                      ),
                      SizedBox(height: 2.h),

                      _buildFieldLabel('State *', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _stateController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration('e.g. Karnataka', Icons.map_outlined, isDark),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'State is required' : null,
                      ),
                      SizedBox(height: 2.h),

                      _buildFieldLabel('Country *', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _countryController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration('e.g. India', Icons.public_rounded, isDark),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Country is required' : null,
                      ),
                      SizedBox(height: 2.h),

                      _buildFieldLabel('Pincode *', isDark),
                      SizedBox(height: 0.8.h),
                      TextFormField(
                        controller: _pincodeController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: _buildInputDecoration('e.g. 560001', Icons.pin_drop_rounded, isDark),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Pincode is required' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Footer Action Buttons
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 5.2.h,
                    child: OutlinedButton(
                      onPressed: widget.onBack,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.2),
                        foregroundColor: isDark ? Colors.white : Colors.black87,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Back', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: SizedBox(
                    height: 5.2.h,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentYellow,
                        foregroundColor: AppColors.primaryText,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Next: Details', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label, bool isDark) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon, bool isDark) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : AppColors.border,
        width: 1.2,
      ),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? Colors.white38 : Colors.black38,
        fontSize: 13.5.sp,
      ),
      prefixIcon: Icon(icon, color: isDark ? Colors.white60 : Colors.black54, size: 20),
      filled: true,
      fillColor: isDark ? const Color(0xFF262630) : const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentYellow, width: 1.8),
      ),
    );
  }

  Widget _buildMapBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
    bool isAccent = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isAccent
                ? AppColors.accentYellow
                : (isDark ? const Color(0xFF262630) : Colors.white),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 20,
            color: isAccent
                ? AppColors.primaryText
                : (isDark ? Colors.white : Colors.black87),
          ),
        ),
      ),
    );
  }

  void _showExpandedMapModal(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (ctx) {
        LatLng tempLocation = _currentLocation;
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
                  // Floating Controls
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildMapBtn(
                          icon: Icons.add_rounded,
                          onTap: () {
                            final zoom = dialogMapController.camera.zoom;
                            dialogMapController.move(dialogMapController.camera.center, zoom + 1);
                          },
                          isDark: isDark,
                        ),
                        const SizedBox(height: 8),
                        _buildMapBtn(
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
                  // Bottom Confirm Button
                  Positioned(
                    bottom: 30,
                    left: 20,
                    right: 20,
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _currentLocation = tempLocation;
                          });
                          _mapController.move(tempLocation, 15.0);
                          _reverseGeocode(tempLocation);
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
