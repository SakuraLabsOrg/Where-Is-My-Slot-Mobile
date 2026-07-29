import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/parking_entity.dart';

/// SpatialFloorMap renders multi-lane, multi-gate, multi-directional indoor smart parking layouts
/// suitable for large facilities like LuLu Mall (multiple gates, dual lanes, directional exits).
class SpatialFloorMap extends StatelessWidget {
  final List<ParkingSlotEntity> slots;
  final int floorIndex;
  final Function(ParkingSlotEntity)? onSlotTapped;

  const SpatialFloorMap({
    super.key,
    required this.slots,
    this.floorIndex = 0,
    this.onSlotTapped,
  });

  Color _getStallBorderColor(ParkingSlotState state, ParkingVehicleType vehicleType) {
    if (vehicleType == ParkingVehicleType.vip) return AppColors.primary;
    if (vehicleType == ParkingVehicleType.ev) return AppColors.accentGreen;
    switch (state) {
      case ParkingSlotState.available:
        return AppColors.accentGreen;
      case ParkingSlotState.reserved:
        return AppColors.accentYellow;
      case ParkingSlotState.occupied:
        return Colors.white24;
      case ParkingSlotState.maintenance:
        return AppColors.errorRed;
    }
  }

  IconData _getVehicleIcon(ParkingVehicleType type) {
    switch (type) {
      case ParkingVehicleType.bike:
        return Icons.two_wheeler_rounded;
      case ParkingVehicleType.ev:
        return Icons.electric_car_rounded;
      case ParkingVehicleType.handicap:
        return Icons.accessible_forward_rounded;
      case ParkingVehicleType.vip:
        return Icons.star_rounded;
      case ParkingVehicleType.car:
        return Icons.directions_car_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (slots.isEmpty) {
      return const Center(child: Text('No slots available on this floor.'));
    }

    final scenario = floorIndex % 4;
    final topRowSlots = slots.where((s) => s.rowIndex == 0).toList();
    final bottomRowSlots = slots.where((s) => s.rowIndex > 0).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          // Multi-Gate Entrance & Hub Header
          _buildHeaderLandmarks(scenario),
          const SizedBox(height: 12),

          // Top Parking Stalls Row
          _buildStallRow(topRowSlots, isDark),

          // Driving Lane 1 (Northbound)
          _buildLaneBar('LANE A ━ NORTHBOUND (NH544)', Icons.arrow_forward_rounded, isDark),

          // Middle Island Stalls Row (For Multi-Lane Facilities)
          if (scenario == 0 || scenario == 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildStallRow(bottomRowSlots, isDark),
            ),

          // Driving Lane 2 (Southbound Exit Connection)
          _buildLaneBar('LANE B ━ SOUTHBOUND (EXPRESS EXIT)', Icons.arrow_back_rounded, isDark),

          // Bottom Parking Stalls Row
          _buildStallRow(bottomRowSlots.isNotEmpty ? bottomRowSlots : topRowSlots, isDark),

          const SizedBox(height: 14),

          // Multi-Exit Gate Landmarks with Directional Exits
          _buildFooterLandmarks(scenario),
        ],
      ),
    );
  }

  Widget _buildHeaderLandmarks(int scenario) {
    switch (scenario) {
      case 1:
        return _buildBadgeRow(
          leftIcon: Icons.bolt_rounded,
          leftText: '⚡ EV CHARGING BAY 1',
          leftColor: AppColors.accentGreen,
          rightIcon: Icons.login_rounded,
          rightText: 'NORTH GATE 2 (METRO) ↑',
          rightColor: AppColors.accentYellow,
        );
      case 2:
        return _buildBadgeRow(
          leftIcon: Icons.stars_rounded,
          leftText: 'VIP CONCIERGE LIFT',
          leftColor: AppColors.primary,
          rightIcon: Icons.accessible_forward_rounded,
          rightText: 'ACCESSIBLE GATE 3 ↑',
          rightColor: AppColors.accentYellow,
        );
      case 3:
        return _buildBadgeRow(
          leftIcon: Icons.wb_sunny_rounded,
          leftText: 'SOLAR DECK CANOPY',
          leftColor: AppColors.accentYellow,
          rightIcon: Icons.roofing_rounded,
          rightText: 'ROOFTOP RAMP ↑',
          rightColor: AppColors.accentGreen,
        );
      case 0:
      default:
        return _buildBadgeRow(
          leftIcon: Icons.elevator_rounded,
          leftText: 'HYPERMARKET LIFT 1',
          leftColor: AppColors.primary,
          rightIcon: Icons.login_rounded,
          rightText: 'GATE 1 (NH BYPASS) ↑',
          rightColor: AppColors.accentGreen,
        );
    }
  }

  Widget _buildLaneBar(String label, IconData icon, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black12,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 14, color: AppColors.accentYellow),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 14, color: AppColors.accentYellow),
        ],
      ),
    );
  }

  Widget _buildFooterLandmarks(int scenario) {
    switch (scenario) {
      case 1:
        return _buildBadgeRow(
          leftIcon: Icons.logout_rounded,
          leftText: 'EXIT EAST (NH544) ➡',
          leftColor: AppColors.errorRed,
          rightIcon: Icons.logout_rounded,
          rightText: 'EXIT WEST (CITY) ⬅',
          rightColor: AppColors.errorRed,
        );
      case 2:
        return _buildBadgeRow(
          leftIcon: Icons.stars_rounded,
          leftText: 'EXECUTIVE LIFT 3',
          leftColor: AppColors.primary,
          rightIcon: Icons.logout_rounded,
          rightText: 'VIP PRIVATE EXIT ➡',
          rightColor: AppColors.errorRed,
        );
      case 3:
        return _buildBadgeRow(
          leftIcon: Icons.stairs_rounded,
          leftText: 'STAIRWELL 4',
          leftColor: AppColors.secondaryText,
          rightIcon: Icons.south_east_rounded,
          rightText: 'DOWN RAMP EXIT ↓',
          rightColor: AppColors.errorRed,
        );
      case 0:
      default:
        return _buildBadgeRow(
          leftIcon: Icons.logout_rounded,
          leftText: 'EXIT EAST (NH BYPASS) ➡',
          leftColor: AppColors.errorRed,
          rightIcon: Icons.logout_rounded,
          rightText: 'EXIT WEST (METRO) ⬅',
          rightColor: AppColors.errorRed,
        );
    }
  }

  Widget _buildBadgeRow({
    required IconData leftIcon,
    required String leftText,
    required Color leftColor,
    required IconData rightIcon,
    required String rightText,
    required Color rightColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildBadge(leftIcon, leftText, leftColor),
        _buildBadge(rightIcon, rightText, rightColor),
      ],
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildStallRow(List<ParkingSlotEntity> rowSlots, bool isDark) {
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: rowSlots.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final slot = rowSlots[index];
          final borderColor = _getStallBorderColor(slot.state, slot.vehicleType);
          final isAvailable = slot.state == ParkingSlotState.available;

          return GestureDetector(
            onTap: () {
              if (onSlotTapped != null) onSlotTapped!(slot);
            },
            child: Container(
              width: 56,
              decoration: BoxDecoration(
                color: isAvailable
                    ? borderColor.withValues(alpha: 0.12)
                    : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey[200]),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borderColor,
                  width: isAvailable ? 1.8 : 1.0,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getVehicleIcon(slot.vehicleType),
                    size: 18,
                    color: isAvailable
                        ? borderColor
                        : (isDark ? Colors.white38 : Colors.black38),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    slot.slotNumber,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isAvailable
                          ? (isDark ? AppColors.darkPrimaryText : AppColors.primaryText)
                          : (isDark ? Colors.white38 : Colors.black38),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
