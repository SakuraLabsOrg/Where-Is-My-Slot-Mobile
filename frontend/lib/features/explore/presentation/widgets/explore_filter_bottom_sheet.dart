import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_button.dart';

class ExploreFilterBottomSheet extends StatefulWidget {
  const ExploreFilterBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ExploreFilterBottomSheet(),
    );
  }

  @override
  State<ExploreFilterBottomSheet> createState() => _ExploreFilterBottomSheetState();
}

class _ExploreFilterBottomSheetState extends State<ExploreFilterBottomSheet> {
  double _distanceKm = 10.0;
  bool _openNow = true;
  bool _verifiedOnly = false;
  bool _parkingAvailable = false;
  bool _hasOffers = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white30 : Colors.black26,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explore Filters',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _distanceKm = 10.0;
                    _openNow = false;
                    _verifiedOnly = false;
                    _parkingAvailable = false;
                    _hasOffers = false;
                  });
                },
                child: const Text(
                  'Reset All',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.errorRed,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Maximum Distance: ${_distanceKm.toInt()} km',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                    ),
                  ),
                  Slider(
                    value: _distanceKm,
                    min: 1.0,
                    max: 50.0,
                    activeColor: AppColors.accentYellow,
                    inactiveColor: isDark ? Colors.white12 : Colors.black12,
                    onChanged: (v) => setState(() => _distanceKm = v),
                  ),
                  const SizedBox(height: 16),
                  _buildToggleTile('Open Now', _openNow, (v) => setState(() => _openNow = v), isDark),
                  _buildToggleTile('Verified Stores Only', _verifiedOnly, (v) => setState(() => _verifiedOnly = v), isDark),
                  _buildToggleTile('Parking Available', _parkingAvailable, (v) => setState(() => _parkingAvailable = v), isDark),
                  _buildToggleTile('Active Deals & Offers', _hasOffers, (v) => setState(() => _hasOffers = v), isDark),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'Apply Filters',
            variant: AppButtonVariant.primary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile(String title, bool value, ValueChanged<bool> onChanged, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
          ),
        ),
        value: value,
        activeColor: AppColors.primaryText,
        activeTrackColor: AppColors.accentYellow,
        onChanged: onChanged,
      ),
    );
  }
}
