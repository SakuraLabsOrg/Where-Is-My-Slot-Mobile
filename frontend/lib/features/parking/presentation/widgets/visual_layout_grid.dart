import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../domain/entities/parking_entity.dart';

class VisualLayoutGrid extends StatelessWidget {
  final List<ParkingSlotEntity> slots;
  final bool isBuilderMode;
  final Function(ParkingSlotEntity)? onSlotTapped;

  const VisualLayoutGrid({
    super.key,
    required this.slots,
    this.isBuilderMode = false,
    this.onSlotTapped,
  });

  Color _getSlotColor(ParkingSlotState state) {
    switch (state) {
      case ParkingSlotState.available:
        return Colors.green[600]!;
      case ParkingSlotState.occupied:
        return Colors.red[600]!;
      case ParkingSlotState.reserved:
        return Colors.amber[600]!;
      case ParkingSlotState.maintenance:
      default:
        return Colors.grey[600]!;
    }
  }

  IconData _getVehicleIcon(ParkingVehicleType type) {
    switch (type) {
      case ParkingVehicleType.bike:
        return Icons.motorcycle_rounded;
      case ParkingVehicleType.ev:
        return Icons.electric_car_rounded;
      case ParkingVehicleType.handicap:
        return Icons.accessible_forward_rounded;
      case ParkingVehicleType.vip:
        return Icons.star_rounded;
      case ParkingVehicleType.car:
      default:
        return Icons.directions_car_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return const Center(child: Text('No slots defined in this section.'));
    }

    // Determine grid columns count (maximum colIndex + 1)
    final maxCol = slots.map((s) => s.colIndex).reduce((curr, next) => curr > next ? curr : next) + 1;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: maxCol,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.1,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        final slotColor = _getSlotColor(slot.state);

        return GestureDetector(
          onTap: () {
            if (onSlotTapped != null) {
              onSlotTapped!(slot);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: slotColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10.sp),
              border: Border.all(color: slotColor, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getVehicleIcon(slot.vehicleType),
                  color: slotColor,
                  size: 16.sp,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  slot.customLabel ?? slot.slotNumber,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: slotColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
