import 'package:equatable/equatable.dart';

enum ParkingVehicleType { car, bike, ev, handicap, vip }
enum ParkingSlotState { available, occupied, reserved, maintenance }

class ParkingSlotEntity extends Equatable {
  final String id;
  final String slotNumber;
  final ParkingVehicleType vehicleType;
  final ParkingSlotState state;
  final int rowIndex;
  final int colIndex;
  final String? customLabel;

  const ParkingSlotEntity({
    required this.id,
    required this.slotNumber,
    required this.vehicleType,
    required this.state,
    required this.rowIndex,
    required this.colIndex,
    this.customLabel,
  });

  @override
  List<Object?> get props => [id, slotNumber, vehicleType, state, rowIndex, colIndex, customLabel];

  ParkingSlotEntity copyWith({
    String? id,
    String? slotNumber,
    ParkingVehicleType? vehicleType,
    ParkingSlotState? state,
    int? rowIndex,
    int? colIndex,
    String? customLabel,
  }) {
    return ParkingSlotEntity(
      id: id ?? this.id,
      slotNumber: slotNumber ?? this.slotNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      state: state ?? this.state,
      rowIndex: rowIndex ?? this.rowIndex,
      colIndex: colIndex ?? this.colIndex,
      customLabel: customLabel ?? this.customLabel,
    );
  }
}

class ParkingSectionEntity extends Equatable {
  final String id;
  final String name;
  final List<ParkingSlotEntity> slots;

  const ParkingSectionEntity({
    required this.id,
    required this.name,
    required this.slots,
  });

  @override
  List<Object?> get props => [id, name, slots];
}

class ParkingFloorEntity extends Equatable {
  final String id;
  final String name;
  final int floorLevel;
  final List<ParkingSectionEntity> sections;

  const ParkingFloorEntity({
    required this.id,
    required this.name,
    required this.floorLevel,
    required this.sections,
  });

  @override
  List<Object?> get props => [id, name, floorLevel, sections];
}

class ParkingAreaEntity extends Equatable {
  final String id;
  final String businessId;
  final String name;
  final String shopName;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final bool isIndoor;
  final bool isCovered;
  final double entryFee;
  final String workingHours;
  final double? entranceLat;
  final double? entranceLng;
  final double? exitLat;
  final double? exitLng;
  final String? imageUrl;
  final double rating;
  final List<ParkingFloorEntity> floors;

  const ParkingAreaEntity({
    required this.id,
    required this.businessId,
    required this.name,
    required this.shopName,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.isIndoor,
    required this.isCovered,
    required this.entryFee,
    required this.workingHours,
    this.entranceLat,
    this.entranceLng,
    this.exitLat,
    this.exitLng,
    this.imageUrl,
    this.rating = 5.0,
    required this.floors,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        name,
        shopName,
        address,
        city,
        latitude,
        longitude,
        isIndoor,
        isCovered,
        entryFee,
        workingHours,
        entranceLat,
        entranceLng,
        exitLat,
        exitLng,
        imageUrl,
        rating,
        floors,
      ];

  int get availableSlotsCount {
    int count = 0;
    for (var floor in floors) {
      for (var section in floor.sections) {
        for (var slot in section.slots) {
          if (slot.state == ParkingSlotState.available) {
            count++;
          }
        }
      }
    }
    return count;
  }

  int get totalSlotsCount {
    int count = 0;
    for (var floor in floors) {
      for (var section in floor.sections) {
        count += section.slots.length;
      }
    }
    return count;
  }
}
