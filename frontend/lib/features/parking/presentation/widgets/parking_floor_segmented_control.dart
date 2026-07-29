import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/parking_entity.dart';

class ParkingFloorSegmentedControl extends StatelessWidget {
  final List<ParkingFloorEntity> floors;
  final int selectedIndex;
  final ValueChanged<int> onFloorSelected;

  const ParkingFloorSegmentedControl({
    super.key,
    required this.floors,
    required this.selectedIndex,
    required this.onFloorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (floors.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        children: List.generate(floors.length, (index) {
          final floor = floors[index];
          final isSelected = selectedIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onFloorSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accentYellow : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    floor.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                      color: isSelected
                          ? Colors.black
                          : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
