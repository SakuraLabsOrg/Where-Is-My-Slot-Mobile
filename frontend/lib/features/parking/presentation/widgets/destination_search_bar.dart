import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DestinationSearchBar extends StatelessWidget {
  final ValueChanged<String> onDestinationSelected;

  const DestinationSearchBar({
    super.key,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final quickChips = [
      'Hypermarket',
      'Cinema',
      'Food Court',
      'Apple Store',
      'Gym',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardBackground : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.stars_rounded, size: 20, color: AppColors.accentYellow),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Where are you going in this complex?',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  ),
                ),
              ),
              const Icon(Icons.search_rounded, size: 20, color: AppColors.secondaryText),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: quickChips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final chip = quickChips[index];
              return ChoiceChip(
                label: Text(chip, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                selected: false,
                onSelected: (_) => onDestinationSelected(chip),
                backgroundColor: isDark ? Colors.white10 : Colors.grey[200],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              );
            },
          ),
        ),
      ],
    );
  }
}
