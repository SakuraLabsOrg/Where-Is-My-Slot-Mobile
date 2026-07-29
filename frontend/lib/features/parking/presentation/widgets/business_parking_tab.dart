import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../domain/entities/parking_entity.dart';
import 'parking_availability_card.dart';

class BusinessParkingTab extends StatelessWidget {
  final String businessId;
  final String businessName;
  final ParkingAreaEntity? parkingArea;

  const BusinessParkingTab({
    super.key,
    required this.businessId,
    required this.businessName,
    this.parkingArea,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final area = parkingArea ??
        ParkingAreaEntity(
          id: 'p-$businessId',
          businessId: businessId,
          name: '$businessName Parking Complex',
          shopName: businessName,
          address: 'Main Entrance Corridor',
          city: 'Kochi',
          latitude: 9.9312,
          longitude: 76.2673,
          isIndoor: true,
          isCovered: true,
          entryFee: 25.0,
          workingHours: '24/7',
          floors: const [
            ParkingFloorEntity(
              id: 'fl-1',
              name: 'Floor B1',
              floorLevel: -1,
              sections: [
                ParkingSectionEntity(
                  id: 'sec-1',
                  name: 'Section A',
                  slots: [
                    ParkingSlotEntity(
                      id: 'slot-1',
                      slotNumber: 'B1-12',
                      vehicleType: ParkingVehicleType.car,
                      state: ParkingSlotState.available,
                      rowIndex: 0,
                      colIndex: 0,
                    ),
                  ],
                ),
              ],
            ),
          ],
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ParkingAvailabilityCard(
            title: area.name,
            availableSlots: area.availableSlotsCount > 0 ? area.availableSlotsCount : 8,
            totalSlots: area.totalSlotsCount > 0 ? area.totalSlotsCount : 15,
            entryFee: area.entryFee,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardBackground : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.accentYellow),
                    const SizedBox(width: 8),
                    Text(
                      'Facility Info',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '• Indoor & Covered Parking with EV Charging Bays',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  '• Direct Lift Elevator access to $businessName',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  '• 24/7 Security & License Plate Camera Recognition',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'Reserve Slot at $businessName',
            variant: AppButtonVariant.primary,
            icon: Icons.local_parking_rounded,
            onPressed: () => context.push('/parking/details?areaId=${area.id}'),
          ),
        ],
      ),
    );
  }
}
