import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final mockOffers = [
      {'title': 'Flat 50% Off Parking Fee', 'code': 'AETHER50', 'place': 'LuLu Mall'},
      {'title': 'Buy 1 Get 1 Cinema Ticket', 'code': 'CINEMA26', 'place': 'PVR Forum'},
      {'title': 'Free EV Charge First 30m', 'code': 'FREECHARGE', 'place': 'Kochi Airport'},
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Offers & Flash Deals', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: mockOffers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final offer = mockOffers[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardBackground : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accentYellow),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_offer_rounded, size: 32, color: AppColors.accentYellow),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer['title']!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${offer['place']!} • Code: ${offer['code']!}',
                        style: const TextStyle(fontSize: 11, color: AppColors.accentYellow),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
