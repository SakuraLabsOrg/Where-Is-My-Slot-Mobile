import 'package:equatable/equatable.dart';

enum ParkingVehicleType { car, bike, ev, handicap, vip }
enum ParkingSlotState { available, occupied, reserved, maintenance }

/// Direction a gate faces. Used for entry/exit orientation in the spatial canvas.
enum GateDirection { north, south, east, west }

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

/// A section (zone) within a floor.
/// `laneCount` × 2 rows of `slotsPerSide` slots each, separated by drive lanes.
class ParkingSectionEntity extends Equatable {
  final String id;
  final String name;
  final List<ParkingSlotEntity> slots;

  // Layout metadata — set by the Business Owner Layout Builder
  final String? zoneType;   // 'general' | 'ev' | 'vip' | 'bike' | 'handicap'
  final int laneCount;      // how many drive lanes this zone has
  final int slotsPerSide;   // slots on each side of each drive lane
  final bool isTwoWay;      // two-way or one-way drive lane

  const ParkingSectionEntity({
    required this.id,
    required this.name,
    required this.slots,
    this.zoneType,
    this.laneCount = 1,
    this.slotsPerSide = 10,
    this.isTwoWay = true,
  });

  @override
  List<Object?> get props => [id, name, slots, zoneType, laneCount, slotsPerSide, isTwoWay];

  ParkingSectionEntity copyWith({
    String? id,
    String? name,
    List<ParkingSlotEntity>? slots,
    String? zoneType,
    int? laneCount,
    int? slotsPerSide,
    bool? isTwoWay,
  }) {
    return ParkingSectionEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      slots: slots ?? this.slots,
      zoneType: zoneType ?? this.zoneType,
      laneCount: laneCount ?? this.laneCount,
      slotsPerSide: slotsPerSide ?? this.slotsPerSide,
      isTwoWay: isTwoWay ?? this.isTwoWay,
    );
  }
}

/// A physical floor (or level) of the parking area.
/// Includes gate metadata so the spatial canvas can show real entry/exit direction.
class ParkingFloorEntity extends Equatable {
  final String id;
  final String name;
  final int floorLevel;
  final List<ParkingSectionEntity> sections;

  // Gate metadata — configured by the Business Owner Layout Builder
  final String? entryGateLabel;         // e.g. "Main Gate"
  final GateDirection? entryGateDirection; // which direction traffic enters from
  final String? exitGateLabel;          // e.g. "Exit Ramp"
  final GateDirection? exitGateDirection;

  const ParkingFloorEntity({
    required this.id,
    required this.name,
    required this.floorLevel,
    required this.sections,
    this.entryGateLabel,
    this.entryGateDirection,
    this.exitGateLabel,
    this.exitGateDirection,
  });

  @override
  List<Object?> get props => [
        id, name, floorLevel, sections,
        entryGateLabel, entryGateDirection,
        exitGateLabel, exitGateDirection,
      ];

  ParkingFloorEntity copyWith({
    String? id,
    String? name,
    int? floorLevel,
    List<ParkingSectionEntity>? sections,
    String? entryGateLabel,
    GateDirection? entryGateDirection,
    String? exitGateLabel,
    GateDirection? exitGateDirection,
  }) {
    return ParkingFloorEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      floorLevel: floorLevel ?? this.floorLevel,
      sections: sections ?? this.sections,
      entryGateLabel: entryGateLabel ?? this.entryGateLabel,
      entryGateDirection: entryGateDirection ?? this.entryGateDirection,
      exitGateLabel: exitGateLabel ?? this.exitGateLabel,
      exitGateDirection: exitGateDirection ?? this.exitGateDirection,
    );
  }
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
        id, businessId, name, shopName, address, city,
        latitude, longitude, isIndoor, isCovered,
        entryFee, workingHours,
        entranceLat, entranceLng, exitLat, exitLng,
        imageUrl, rating, floors,
      ];

  int get availableSlotsCount {
    int count = 0;
    for (var floor in floors) {
      for (var section in floor.sections) {
        for (var slot in section.slots) {
          if (slot.state == ParkingSlotState.available) count++;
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
