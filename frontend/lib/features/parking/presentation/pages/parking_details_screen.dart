import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../../../platform/aether/journey/journey_step.dart';
import '../../domain/entities/parking_entity.dart';
import '../bloc/parking_bloc.dart';
import '../bloc/parking_event.dart';
import '../bloc/parking_state.dart';
import '../widgets/parking_details_header.dart';
import '../widgets/parking_smart_stats_card.dart';
import '../widgets/parking_floor_segmented_control.dart';
import '../widgets/aether_spatial_canvas.dart';
import '../widgets/destination_search_bar.dart';
import '../widgets/journey_timeline.dart';
import '../widgets/parking_slot_detail_bottom_sheet.dart';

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
  String _selectedDestination = 'Hypermarket';

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>()..add(ParkingDetailsLoadRequested(widget.areaId));
  }

  @override
  void dispose() {
    _parkingBloc.close();
    super.dispose();
  }

  void _onSlotTap(ParkingAreaEntity area, ParkingFloorEntity floor, ParkingSlotEntity slot) {
    ParkingSlotDetailBottomSheet.show(
      context: context,
      area: area,
      floor: floor,
      slot: slot,
      onReservePressed: () {
        _parkingBloc.add(
          ParkingSlotReservationRequested(
            areaId: area.id,
            floorId: floor.id,
            sectionId: floor.sections.isNotEmpty ? floor.sections.first.id : '',
            slotId: slot.id,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: BlocConsumer<ParkingBloc, ParkingState>(
          listener: (context, state) {
            if (state is ParkingActionSuccess) {
              AppSnackBar.show(context, message: state.message, type: SnackBarType.success);
              final area = state.area;
              final floor = area.floors[_selectedFloorIdx];
              final slot = floor.sections.isNotEmpty && floor.sections.first.slots.isNotEmpty
                  ? floor.sections.first.slots.first
                  : const ParkingSlotEntity(
                      id: '1', slotNumber: 'B2-18', vehicleType: ParkingVehicleType.car, state: ParkingSlotState.reserved, rowIndex: 0, colIndex: 0);

              context.push('/parking/pass', extra: {'area': area, 'floor': floor, 'slot': slot});
            }
            if (state is ParkingLoadFailure) {
              AppSnackBar.show(context, message: state.errorMessage, type: SnackBarType.error);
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

              final floor = area.floors[_selectedFloorIdx];
              final currentSlots = floor.sections.isNotEmpty ? floor.sections.first.slots : <ParkingSlotEntity>[];

              final samplePlan = JourneyPlan(
                id: 'plan-1',
                startGatewayId: 'gate-1',
                targetDestinationId: _selectedDestination,
                steps: [
                  JourneyStep(
                    id: 's1',
                    title: 'Enter via Main Gateway 1 (NH Bypass)',
                    description: 'Optimal entrance closest to $_selectedDestination',
                    stepType: JourneyStepType.gateway,
                    nodeId: 'gate-1',
                  ),
                  const JourneyStep(
                    id: 's2',
                    title: 'Follow Main Corridor Lane A',
                    description: 'Drive 80m northbound following yellow arrows',
                    stepType: JourneyStepType.route,
                    nodeId: 'lane-1',
                  ),
                  const JourneyStep(
                    id: 's3',
                    title: 'Park in Reserved Bay B2-18',
                    description: 'Secure vehicle in designated asset space',
                    stepType: JourneyStepType.destination,
                    nodeId: 'slot-b2-18',
                  ),
                  JourneyStep(
                    id: 's4',
                    title: 'Walk to $_selectedDestination Entrance',
                    description: '35m walk via Elevator Hub 1',
                    stepType: JourneyStepType.transportHub,
                    nodeId: 'lift-1',
                  ),
                ],
                totalEstimatedSeconds: 240,
              );

              return Stack(
                children: [
                  CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: ParkingDetailsHeader(
                          title: area.name,
                          shopName: area.shopName,
                          address: area.address,
                          imageUrl: area.imageUrl,
                          onBackTap: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/parking');
                            }
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DestinationSearchBar(
                                onDestinationSelected: (dest) {
                                  setState(() => _selectedDestination = dest);
                                  AppSnackBar.show(context, message: 'Re-routing journey to $dest...', type: SnackBarType.info);
                                },
                              ),
                              const SizedBox(height: 20),
                              ParkingSmartStatsCard(
                                availableSlots: area.availableSlotsCount,
                                totalSlots: area.totalSlotsCount,
                                floorsCount: area.floors.length,
                                entryFee: area.entryFee,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Select Floor Level',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ParkingFloorSegmentedControl(
                                floors: area.floors,
                                selectedIndex: _selectedFloorIdx,
                                onFloorSelected: (idx) => setState(() => _selectedFloorIdx = idx),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Digital Spatial Canvas (${floor.name})',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 10),
                              AetherSpatialCanvas(
                                floor: floor,
                                floorIndex: _selectedFloorIdx,
                                onSlotTapped: (slot) => _onSlotTap(area, floor, slot),
                              ),
                              const SizedBox(height: 20),
                              JourneyTimeline(plan: samplePlan),
                              const SizedBox(height: 120),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCardBackground : Colors.white,
                        border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Reserve Preferred Slot',
                              variant: AppButtonVariant.primary,
                              onPressed: () {
                                if (currentSlots.isNotEmpty) {
                                  _onSlotTap(area, floor, currentSlots.first);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
