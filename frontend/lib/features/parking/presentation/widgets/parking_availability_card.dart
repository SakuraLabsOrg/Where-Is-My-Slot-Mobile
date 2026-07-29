import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/parking_occupancy_ring.dart';

class ParkingAvailabilityCard extends StatelessWidget {
  final String title;
  final int availableSlots;
  final int totalSlots;
  final double entryFee;

  const ParkingAvailabilityCard({
    super.key,
    required this.title,
    required this.availableSlots,
    required this.totalSlots,
    required this.entryFee,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final percentage = totalSlots > 0 ? (totalSlots - availableSlots) / totalSlots : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentYellow.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          ParkingOccupancyRing(
            percentage: percentage,
            availableSlots: availableSlots,
            totalSlots: totalSlots,
            size: 64,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$availableSlots of $totalSlots slots available',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entryFee == 0 ? 'Free Parking' : 'Rate: ₹${entryFee.toInt()}/hr',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.accentYellow,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
