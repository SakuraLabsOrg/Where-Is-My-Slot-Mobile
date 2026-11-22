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
import '../bloc/business_bloc.dart';

class ParkingManagementScreen extends StatefulWidget {
  const ParkingManagementScreen({super.key});

  @override
  State<ParkingManagementScreen> createState() => _ParkingManagementScreenState();
}

class _ParkingManagementScreenState extends State<ParkingManagementScreen> {
  late ParkingBloc _parkingBloc;

  String get _businessCity {
    final biz = getIt<BusinessBloc>().state.activeBusiness;
    if (biz != null && biz.city.trim().isNotEmpty) return biz.city.trim();
    return 'Bengaluru';
  }

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>()..add(ParkingAreasLoadRequested(_businessCity));
  }

  @override
  void dispose() {
    _parkingBloc.close();
    super.dispose();
  }

  void _addParking() {
    final biz = getIt<BusinessBloc>().state.activeBusiness;
    if (biz == null || biz.id.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'Business profile must be loaded before adding a parking area.',
        type: SnackBarType.warning,
      );
      return;
    }
    final newArea = ParkingAreaEntity(
      id: 'p-new-${DateTime.now().millisecondsSinceEpoch}',
      businessId: biz.id,
      name: '${biz.name} Parking',
      shopName: biz.name,
      address: biz.address,
      city: _businessCity,
      latitude: biz.latitude,
      longitude: biz.longitude,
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
              _parkingBloc.add(ParkingAreasLoadRequested(_businessCity));
            } else if (state is ParkingLoadFailure) {
              AppSnackBar.show(
                context,
                message: state.errorMessage,
                type: SnackBarType.error,
              );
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
            if (state is ParkingLoadFailure) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.errorMessage, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _parkingBloc.add(ParkingAreasLoadRequested(_businessCity)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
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
