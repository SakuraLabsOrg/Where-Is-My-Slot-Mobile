import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CategoryItemData {
  final String id;
  final String label;
  final IconData icon;

  const CategoryItemData({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class ExploreCategoriesSection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onCategorySelected;

  static const List<CategoryItemData> categories = [
    CategoryItemData(id: 'all', label: 'All', icon: Icons.apps_rounded),
    CategoryItemData(id: 'restaurant', label: 'Restaurant', icon: Icons.restaurant_rounded),
    CategoryItemData(id: 'retail', label: 'Retail', icon: Icons.storefront_rounded),
    CategoryItemData(id: 'service', label: 'Service', icon: Icons.home_repair_service_rounded),
    CategoryItemData(id: 'health', label: 'Health', icon: Icons.health_and_safety_rounded),
  ];

  const ExploreCategoriesSection({
    super.key,
    required this.selectedIndex,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explore Categories',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              Text(
                'View All (${categories.length})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () => onCategorySelected(index),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentYellow
                            : (isDark
                                ? AppColors.darkCardBackground
                                : Colors.white),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentYellow
                              : (isDark ? AppColors.darkBorder : AppColors.border),
                          width: isSelected ? 2.0 : 1.2,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: AppColors.accentYellow.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          else
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: Icon(
                        cat.icon,
                        size: 22,
                        color: isSelected
                            ? AppColors.primaryText
                            : (isDark
                                ? AppColors.darkPrimaryText
                                : AppColors.primaryText),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected
                            ? (isDark ? AppColors.accentYellow : AppColors.primaryText)
                            : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
