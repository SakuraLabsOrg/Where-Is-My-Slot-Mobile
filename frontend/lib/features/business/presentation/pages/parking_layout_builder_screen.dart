import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../parking/presentation/bloc/parking_bloc.dart';
import '../../../parking/presentation/bloc/parking_event.dart';
import '../../../parking/presentation/bloc/parking_state.dart';
import '../../../parking/domain/entities/parking_entity.dart';
import '../../../parking/presentation/widgets/visual_layout_grid.dart';

class ParkingLayoutBuilderScreen extends StatefulWidget {
  final String areaId;

  const ParkingLayoutBuilderScreen({
    super.key,
    required this.areaId,
  });

  @override
  State<ParkingLayoutBuilderScreen> createState() => _ParkingLayoutBuilderScreenState();
}

class _ParkingLayoutBuilderScreenState extends State<ParkingLayoutBuilderScreen> {
  late ParkingBloc _parkingBloc;
  ParkingAreaEntity? _editingArea;
  int _selectedFloorIdx = 0;

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>()..add(ParkingDetailsLoadRequested(widget.areaId));
  }

  void _onSlotTapped(ParkingSlotEntity slot) {
    if (_editingArea == null) return;
    
    // Open Edit Dialog for Slot properties
    showDialog(
      context: context,
      builder: (context) {
        ParkingVehicleType vehicleType = slot.vehicleType;
        ParkingSlotState slotState = slot.state;
        final labelController = TextEditingController(text: slot.customLabel);

        return AlertDialog(
          title: Text('Edit Slot ${slot.slotNumber}'),
          content: StatefulBuilder(builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<ParkingVehicleType>(
                  value: vehicleType,
                  isExpanded: true,
                  items: ParkingVehicleType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name.toUpperCase()))).toList(),
                  onChanged: (val) => setDialogState(() => vehicleType = val!),
                ),
                DropdownButton<ParkingSlotState>(
                  value: slotState,
                  isExpanded: true,
                  items: ParkingSlotState.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name.toUpperCase()))).toList(),
                  onChanged: (val) => setDialogState(() => slotState = val!),
                ),
                TextField(
                  controller: labelController,
                  decoration: const InputDecoration(labelText: 'Custom Label (Optional)'),
                ),
              ],
            );
          }),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _updateSlotProperties(slot.id, vehicleType, slotState, labelController.text);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _updateSlotProperties(String slotId, ParkingVehicleType type, ParkingSlotState state, String label) {
    if (_editingArea == null) return;

    final updatedFloors = _editingArea!.floors.asMap().entries.map((entry) {
      final floorIdx = entry.key;
      final floor = entry.value;
      if (floorIdx != _selectedFloorIdx) return floor;

      final updatedSections = floor.sections.map((sec) {
        final updatedSlots = sec.slots.map((s) {
          if (s.id == slotId) {
            return s.copyWith(vehicleType: type, state: state, customLabel: label.isNotEmpty ? label : null);
          }
          return s;
        }).toList();
        return ParkingSectionEntity(id: sec.id, name: sec.name, slots: updatedSlots);
      }).toList();

      return ParkingFloorEntity(id: floor.id, name: floor.name, floorLevel: floor.floorLevel, sections: updatedSections);
    }).toList();

    setState(() {
      _editingArea = ParkingAreaEntity(
        id: _editingArea!.id,
        businessId: _editingArea!.businessId,
        name: _editingArea!.name,
        shopName: _editingArea!.shopName,
        address: _editingArea!.address,
        city: _editingArea!.city,
        latitude: _editingArea!.latitude,
        longitude: _editingArea!.longitude,
        isIndoor: _editingArea!.isIndoor,
        isCovered: _editingArea!.isCovered,
        entryFee: _editingArea!.entryFee,
        workingHours: _editingArea!.workingHours,
        floors: updatedFloors,
      );
    });
  }

  void _saveLayout() {
    if (_editingArea == null) return;
    _parkingBloc.add(ParkingLayoutSaveRequested(areaId: _editingArea!.id, floors: _editingArea!.floors));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Layout Builder'),
          actions: [
            TextButton(
              onPressed: _saveLayout,
              child: const Text('Save Layout', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: BlocConsumer<ParkingBloc, ParkingState>(
          listener: (context, state) {
            if (state is ParkingDetailsLoadSuccess) {
              setState(() => _editingArea = state.area);
            }
            if (state is ParkingActionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
              context.pop();
            }
          },
          builder: (context, state) {
            if (_editingArea == null) {
              return SkeletonLoader.buildParkingDetailsSkeleton(context);
            }

            // Fallback floor creation if empty
            if (_editingArea!.floors.isEmpty) {
              return Center(
                child: ElevatedButton(
                  onPressed: () {
                    // Create default grid
                    final defaultFloor = ParkingFloorEntity(
                      id: 'floor-g',
                      name: 'Ground Floor',
                      floorLevel: 0,
                      sections: [
                        ParkingSectionEntity(
                          id: 'sec-1',
                          name: 'Section 1',
                          slots: List.generate(12, (index) => ParkingSlotEntity(
                            id: 'slot-$index',
                            slotNumber: 'P-$index',
                            vehicleType: ParkingVehicleType.car,
                            state: ParkingSlotState.available,
                            rowIndex: index ~/ 4,
                            colIndex: index % 4,
                          )),
                        ),
                      ],
                    );
                    setState(() {
                      _editingArea = ParkingAreaEntity(
                        id: _editingArea!.id,
                        businessId: _editingArea!.businessId,
                        name: _editingArea!.name,
                        shopName: _editingArea!.shopName,
                        address: _editingArea!.address,
                        city: _editingArea!.city,
                        latitude: _editingArea!.latitude,
                        longitude: _editingArea!.longitude,
                        isIndoor: _editingArea!.isIndoor,
                        isCovered: _editingArea!.isCovered,
                        entryFee: _editingArea!.entryFee,
                        workingHours: _editingArea!.workingHours,
                        floors: [defaultFloor],
                      );
                    });
                  },
                  child: const Text('Initialize 4x3 Slots Grid'),
                ),
              );
            }

            final floor = _editingArea!.floors[_selectedFloorIdx];

            return SingleChildScrollView(
              padding: EdgeInsets.all(5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_editingArea!.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  SizedBox(height: 2.h),
                  Row(
                    children: List.generate(_editingArea!.floors.length, (idx) {
                      return ChoiceChip(
                        label: Text(_editingArea!.floors[idx].name),
                        selected: idx == _selectedFloorIdx,
                        onSelected: (val) {
                          if (val) setState(() => _selectedFloorIdx = idx);
                        },
                      );
                    }),
                  ),
                  SizedBox(height: 3.h),
                  VisualLayoutGrid(
                    slots: floor.sections.isNotEmpty ? floor.sections.first.slots : [],
                    isBuilderMode: true,
                    onSlotTapped: _onSlotTapped,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
