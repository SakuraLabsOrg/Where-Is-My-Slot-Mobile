import 'package:equatable/equatable.dart';
import '../../domain/entities/parking_entity.dart';

abstract class ParkingEvent extends Equatable {
  const ParkingEvent();

  @override
  List<Object?> get props => [];
}

class ParkingAreasLoadRequested extends ParkingEvent {
  final String city;
  const ParkingAreasLoadRequested(this.city);

  @override
  List<Object?> get props => [city];
}

class ParkingDetailsLoadRequested extends ParkingEvent {
  final String id;
  const ParkingDetailsLoadRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class ParkingSlotReservationRequested extends ParkingEvent {
  final String areaId;
  final String floorId;
  final String sectionId;
  final String slotId;

  const ParkingSlotReservationRequested({
    required this.areaId,
    required this.floorId,
    required this.sectionId,
    required this.slotId,
  });

  @override
  List<Object?> get props => [areaId, floorId, sectionId, slotId];
}

class ParkingLayoutSaveRequested extends ParkingEvent {
  final String areaId;
  final List<ParkingFloorEntity> floors;

  const ParkingLayoutSaveRequested({
    required this.areaId,
    required this.floors,
  });

  @override
  List<Object?> get props => [areaId, floors];
}
