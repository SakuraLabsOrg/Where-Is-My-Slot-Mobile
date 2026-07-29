import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ParkingSmartStatsCard extends StatelessWidget {
  final int availableSlots;
  final int totalSlots;
  final int floorsCount;
  final double entryFee;

  const ParkingSmartStatsCard({
    super.key,
    required this.availableSlots,
    required this.totalSlots,
    required this.floorsCount,
    required this.entryFee,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: _buildStatTile(
            'Available',
            '$availableSlots / $totalSlots',
            Icons.local_parking_rounded,
            AppColors.accentGreen,
            isDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatTile(
            'Rate Fee',
            entryFee == 0.0 ? 'Free' : '₹${entryFee.toInt()}/hr',
            Icons.payments_rounded,
            AppColors.accentYellow,
            isDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatTile(
            'Levels',
            '$floorsCount Floors',
            Icons.layers_rounded,
            AppColors.primary,
            isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
