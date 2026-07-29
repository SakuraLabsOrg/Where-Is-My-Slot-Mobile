import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../domain/entities/parking_entity.dart';

class ParkingSlotDetailBottomSheet extends StatelessWidget {
  final ParkingAreaEntity area;
  final ParkingFloorEntity floor;
  final ParkingSlotEntity slot;
  final VoidCallback onReservePressed;

  const ParkingSlotDetailBottomSheet({
    super.key,
    required this.area,
    required this.floor,
    required this.slot,
    required this.onReservePressed,
  });

  static Future<void> show({
    required BuildContext context,
    required ParkingAreaEntity area,
    required ParkingFloorEntity floor,
    required ParkingSlotEntity slot,
    required VoidCallback onReservePressed,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ParkingSlotDetailBottomSheet(
        area: area,
        floor: floor,
        slot: slot,
        onReservePressed: onReservePressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isAvailable = slot.state == ParkingSlotState.available;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Slot ${slot.slotNumber}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                    ),
                  ),
                  Text(
                    '${floor.name} • ${area.name}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppColors.accentGreen.withValues(alpha: 0.15)
                      : AppColors.errorRed.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isAvailable ? 'AVAILABLE' : slot.state.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: isAvailable ? AppColors.accentGreen : AppColors.errorRed,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              _buildFeatureChip(Icons.directions_walk_rounded, '32 meters to Elevator', isDark),
              const SizedBox(width: 8),
              _buildFeatureChip(Icons.electric_car_rounded, 'EV Charging Station', isDark),
            ],
          ),
          const SizedBox(height: 20),
          if (isAvailable)
            AppButton(
              text: 'Reserve Slot ${slot.slotNumber} Now',
              variant: AppButtonVariant.primary,
              onPressed: () {
                Navigator.pop(context);
                onReservePressed();
              },
            )
          else
            const Center(
              child: Text(
                'This slot is currently occupied or reserved.',
                style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeatureChip(IconData icon, String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.accentYellow),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
