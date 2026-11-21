import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../parking/presentation/bloc/parking_bloc.dart';
import '../../../parking/presentation/bloc/parking_event.dart';
import '../../../parking/presentation/bloc/parking_state.dart';
import '../../../parking/domain/entities/parking_entity.dart';

class ParkingManagementScreen extends StatefulWidget {
  const ParkingManagementScreen({super.key});

  @override
  State<ParkingManagementScreen> createState() => _ParkingManagementScreenState();
}

class _ParkingManagementScreenState extends State<ParkingManagementScreen> {
  late ParkingBloc _parkingBloc;

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>()..add(const ParkingAreasLoadRequested('Bengaluru'));
  }

  void _addParking() {
    // Add default template parking and save
    final newArea = ParkingAreaEntity(
      id: 'p-new-${DateTime.now().millisecondsSinceEpoch}',
      businessId: 'mock-biz-coffee-id',
      name: 'New Area Layout',
      shopName: 'Slot Coffee House',
      address: 'Central Mall Floor 3',
      city: 'Bengaluru',
      latitude: 12.9716,
      longitude: 77.5946,
      isIndoor: true,
      isCovered: true,
      entryFee: 30.0,
      workingHours: '10:00 AM - 10:00 PM',
      floors: const [],
    );
    _parkingBloc.add(ParkingLayoutSaveRequested(areaId: newArea.id, floors: const []));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Manage Parking')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addParking,
          icon: const Icon(Icons.add, color: Colors.black),
          label: const Text('Add Area', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        body: BlocConsumer<ParkingBloc, ParkingState>(
          listener: (context, state) {
            if (state is ParkingActionSuccess) {
              AppSnackBar.show(
                context,
                message: state.message,
                type: SnackBarType.success,
              );
              _parkingBloc.add(const ParkingAreasLoadRequested('Bengaluru'));
            }
          },
          builder: (context, state) {
            if (state is ParkingLoadInProgress) {
              return ListView.builder(
                padding: EdgeInsets.all(4.w),
                itemCount: 3,
                itemBuilder: (context, idx) => SkeletonLoader.buildFeedCardSkeleton(context),
              );
            }
            if (state is ParkingAreasLoadSuccess) {
              final areas = state.areas;
              if (areas.isEmpty) {
                return const Center(child: Text('No managed parking areas found.'));
              }
              return ListView.builder(
                padding: EdgeInsets.all(4.w),
                itemCount: areas.length,
                itemBuilder: (context, idx) {
                  final area = areas[idx];
                  return Card(
                    margin: EdgeInsets.only(bottom: 2.h),
                    child: ListTile(
                      title: Text(area.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${area.floors.length} Floors • ${area.totalSlotsCount} total slots'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        context.push('/business/parking-layout-builder?areaId=${area.id}');
                      },
                    ),
                  );
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
