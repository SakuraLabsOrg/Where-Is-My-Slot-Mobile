import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_button.dart';

class ActiveParkingSessionScreen extends StatelessWidget {
  final String slotNumber;
  final String floorName;
  final String areaName;

  const ActiveParkingSessionScreen({
    super.key,
    this.slotNumber = 'B2-18',
    this.floorName = 'Floor B2',
    this.areaName = 'LuLu International Mall',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Active Parking Session', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBackground : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.accentYellow),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              areaName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : AppColors.primaryText,
                              ),
                            ),
                            Text(
                              '$floorName • Bay $slotNumber',
                              style: const TextStyle(fontSize: 12, color: AppColors.accentYellow),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'PARKED',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentGreen),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _SessionStat(label: 'ELAPSED', value: '01:24:10'),
                        _SessionStat(label: 'REMAINING', value: '00:35:50'),
                        _SessionStat(label: 'FEE', value: '₹25'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Find My Vehicle',
                variant: AppButtonVariant.primary,
                icon: Icons.directions_walk_rounded,
                onPressed: () => context.push('/parking/find-vehicle'),
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'Extend Session (+1 Hour)',
                variant: AppButtonVariant.outline,
                icon: Icons.add_alarm_rounded,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionStat extends StatelessWidget {
  final String label;
  final String value;

  const _SessionStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      ],
    );
  }
}
