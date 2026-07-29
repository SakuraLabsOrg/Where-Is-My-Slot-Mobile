import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ParkingHistoryScreen extends StatelessWidget {
  const ParkingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final historyItems = [
      {'place': 'LuLu International Mall', 'slot': 'B2-18', 'date': 'Today, 02:15 PM', 'fee': '₹25', 'status': 'Active'},
      {'place': 'Forum Mall Kochi', 'slot': 'P1-04', 'date': 'Yesterday', 'fee': '₹30', 'status': 'Completed'},
      {'place': 'Cochin International Airport', 'slot': 'T1-09', 'date': '24 Jul 2026', 'fee': '₹100', 'status': 'Completed'},
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Parking History', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: historyItems.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = historyItems[index];
          final isActive = item['status'] == 'Active';

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardBackground : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isActive ? AppColors.accentYellow : (isDark ? AppColors.darkBorder : AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['place']!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bay ${item['slot']!} • ${item['date']!}',
                      style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                    ),
                  ],
                ),
                Text(
                  item['fee']!,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.accentYellow),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
