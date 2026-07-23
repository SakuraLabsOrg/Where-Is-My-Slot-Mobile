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
                  height: 25.h,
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
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: FloatingActionButton.small(
                            backgroundColor: AppColors.accentYellow,
                            foregroundColor: AppColors.primaryText,
                            onPressed: () => _reverseGeocode(_currentLocation),
                            child: const Icon(Icons.my_location_rounded),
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
}
