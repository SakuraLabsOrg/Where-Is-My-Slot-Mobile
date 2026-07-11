import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../location/presentation/bloc/location_bloc.dart';
import '../../../location/presentation/bloc/location_state.dart';
import '../../domain/entities/parking_entity.dart';
import '../bloc/parking_bloc.dart';
import '../bloc/parking_event.dart';
import '../bloc/parking_state.dart';
import '../widgets/visual_layout_grid.dart';

class ParkingDetailsScreen extends StatefulWidget {
  final String areaId;

  const ParkingDetailsScreen({
    super.key,
    required this.areaId,
  });

  @override
  State<ParkingDetailsScreen> createState() => _ParkingDetailsScreenState();
}

class _ParkingDetailsScreenState extends State<ParkingDetailsScreen> {
  late ParkingBloc _parkingBloc;
  int _selectedFloorIdx = 0;
  double _walkingDistance = 0.0; // In meters

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>()..add(ParkingDetailsLoadRequested(widget.areaId));
    _calculateDistance();
  }

  void _calculateDistance() async {
    final locationState = context.read<LocationBloc>().state;
    if (locationState is LocationLoadSuccess) {
      final userLat = locationState.location.latitude;
      final userLng = locationState.location.longitude;

      // In production, we fetch parking coordinates from the loaded detail state
      // We will perform the Geolocator calculation when details successfully load.
    }
  }

  void _showSlotDetails(ParkingAreaEntity area, ParkingFloorEntity floor, ParkingSlotEntity slot, {bool isReserving = false}) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.sp))),
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: EdgeInsets.all(6.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Slot ${slot.slotNumber}',
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 1.h),
              Text('Vehicle Type: ${slot.vehicleType.name.toUpperCase()}'),
              Text('Status: ${slot.state.name.toUpperCase()}'),
              SizedBox(height: 3.h),
              if (slot.state == ParkingSlotState.available)
                SizedBox(
                  width: double.infinity,
                  height: 5.5.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary),
                    onPressed: isReserving ? null : () {
                      Navigator.pop(context);
                      _parkingBloc.add(
                        ParkingSlotReservationRequested(
                          areaId: area.id,
                          floorId: floor.id,
                          sectionId: floor.sections.first.id,
                          slotId: slot.id,
                        ),
                      );
                    },
                    child: isReserving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black),
                          )
                        : const Text('Reserve Slot Now', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                )
              else
                const Text('This slot is currently occupied or reserved.', style: TextStyle(color: Colors.red)),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Reserve Slot')),
        body: BlocConsumer<ParkingBloc, ParkingState>(
          listener: (context, state) {
            if (state is ParkingActionSuccess) {
              AppSnackBar.show(
                context,
                message: state.message,
                type: SnackBarType.success,
              );
              _parkingBloc.add(ParkingDetailsLoadRequested(widget.areaId)); // Refresh
            }
            if (state is ParkingLoadFailure) {
              AppSnackBar.show(
                context,
                message: state.errorMessage,
                type: SnackBarType.error,
              );
            }
          },
          builder: (context, state) {
            if (state is ParkingLoadInProgress) {
              return SkeletonLoader.buildParkingDetailsSkeleton(context);
            }
            if (state is ParkingLoadFailure) {
              return Center(child: Text(state.errorMessage));
            }
            if (state is ParkingDetailsLoadSuccess || state is ParkingActionSuccess || state is ParkingActionInProgress) {
              final area = state is ParkingDetailsLoadSuccess
                  ? state.area
                  : state is ParkingActionInProgress
                      ? state.area
                      : (state as ParkingActionSuccess).area;
              final isReserving = state is ParkingActionInProgress;
              
              // Calculate walking distance dynamically
              final locationState = context.read<LocationBloc>().state;
              if (locationState is LocationLoadSuccess) {
                _walkingDistance = Geolocator.distanceBetween(
                  locationState.location.latitude,
                  locationState.location.longitude,
                  area.latitude,
                  area.longitude,
                );
              }

              final floor = area.floors[_selectedFloorIdx];

              return Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.all(5.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(area.name, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text(area.address, style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        SizedBox(height: 1.5.h),
                        Row(
                          children: [
                            const Icon(Icons.directions_walk_rounded),
                            SizedBox(width: 1.w),
                            Text('${(_walkingDistance / 1000).toStringAsFixed(1)} km walking distance'),
                            const Spacer(),
                            Text('Fee: ₹${area.entryFee.toInt()}/hr', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        SizedBox(height: 3.h),

                        // Floor Selector Tab Row
                        Row(
                          children: List.generate(area.floors.length, (idx) {
                            final isSel = idx == _selectedFloorIdx;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(area.floors[idx].name),
                                selected: isSel,
                                onSelected: isReserving ? null : (val) {
                                  if (val) setState(() => _selectedFloorIdx = idx);
                                },
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: 3.h),

                        // Interactive Grid
                        Text('Select your Slot:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        SizedBox(height: 1.5.h),
                        VisualLayoutGrid(
                          slots: floor.sections.isNotEmpty ? floor.sections.first.slots : [],
                          onSlotTapped: isReserving ? (_) {} : (slot) => _showSlotDetails(area, floor, slot, isReserving: isReserving),
                        ),
                      ],
                    ),
                  ),
                  // Reservation loading overlay — subtle banner instead of full shimmer
                  if (isReserving)
                    Positioned(
                      top: 0, left: 0, right: 0,
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
                          color: theme.colorScheme.primary.withOpacity(0.9),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                              ),
                              SizedBox(width: 3.w),
                              const Text(
                                'Reserving your slot...',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
