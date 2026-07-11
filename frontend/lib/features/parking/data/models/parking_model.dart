import '../../domain/entities/parking_entity.dart';

class ParkingSlotModel extends ParkingSlotEntity {
  const ParkingSlotModel({
    required super.id,
    required super.slotNumber,
    required super.vehicleType,
    required super.state,
    required super.rowIndex,
    required super.colIndex,
    super.customLabel,
  });

  factory ParkingSlotModel.fromJson(Map<String, dynamic> json) {
    return ParkingSlotModel(
      id: json['id'] as String? ?? '',
      slotNumber: json['slot_number'] as String? ?? '',
      vehicleType: _parseVehicleType(json['vehicle_type'] as String?),
      state: _parseSlotState(json['state'] as String?),
      rowIndex: json['row_index'] as int? ?? 0,
      colIndex: json['col_index'] as int? ?? 0,
      customLabel: json['custom_label'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slot_number': slotNumber,
      'vehicle_type': vehicleType.name,
      'state': state.name,
      'row_index': rowIndex,
      'col_index': colIndex,
      'custom_label': customLabel,
    };
  }

  static ParkingVehicleType _parseVehicleType(String? type) {
    return ParkingVehicleType.values.firstWhere(
      (e) => e.name == type?.toLowerCase(),
      orElse: () => ParkingVehicleType.car,
    );
  }

  static ParkingSlotState _parseSlotState(String? state) {
    return ParkingSlotState.values.firstWhere(
      (e) => e.name == state?.toLowerCase(),
      orElse: () => ParkingSlotState.available,
    );
  }

  factory ParkingSlotModel.fromEntity(ParkingSlotEntity entity) {
    return ParkingSlotModel(
      id: entity.id,
      slotNumber: entity.slotNumber,
      vehicleType: entity.vehicleType,
      state: entity.state,
      rowIndex: entity.rowIndex,
      colIndex: entity.colIndex,
      customLabel: entity.customLabel,
    );
  }
}

class ParkingSectionModel extends ParkingSectionEntity {
  const ParkingSectionModel({
    required super.id,
    required super.name,
    required super.slots,
  });

  factory ParkingSectionModel.fromJson(Map<String, dynamic> json) {
    return ParkingSectionModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slots: (json['slots'] as List<dynamic>?)
              ?.map((e) => ParkingSlotModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slots': slots.map((e) => ParkingSlotModel.fromEntity(e).toJson()).toList(),
    };
  }
}

class ParkingFloorModel extends ParkingFloorEntity {
  const ParkingFloorModel({
    required super.id,
    required super.name,
    required super.floorLevel,
    required super.sections,
  });

  factory ParkingFloorModel.fromJson(Map<String, dynamic> json) {
    return ParkingFloorModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      floorLevel: json['floor_level'] as int? ?? 0,
      sections: (json['sections'] as List<dynamic>?)
              ?.map((e) => ParkingSectionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'floor_level': floorLevel,
      'sections': sections.map((e) => ParkingSectionModel(id: e.id, name: e.name, slots: e.slots).toJson()).toList(),
    };
  }
}

class ParkingAreaModel extends ParkingAreaEntity {
  const ParkingAreaModel({
    required super.id,
    required super.businessId,
    required super.name,
    required super.shopName,
    required super.address,
    required super.city,
    required super.latitude,
    required super.longitude,
    required super.isIndoor,
    required super.isCovered,
    required super.entryFee,
    required super.workingHours,
    super.entranceLat,
    super.entranceLng,
    super.exitLat,
    super.exitLng,
    super.imageUrl,
    super.rating,
    required List<ParkingFloorModel> super.floors,
  });

  factory ParkingAreaModel.fromJson(Map<String, dynamic> json) {
    return ParkingAreaModel(
      id: json['id'] as String? ?? '',
      businessId: json['business_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      shopName: json['shop_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      isIndoor: json['is_indoor'] as bool? ?? false,
      isCovered: json['is_covered'] as bool? ?? false,
      entryFee: (json['entry_fee'] as num?)?.toDouble() ?? 0.0,
      workingHours: json['working_hours'] as String? ?? '',
      entranceLat: (json['entrance_lat'] as num?)?.toDouble(),
      entranceLng: (json['entrance_lng'] as num?)?.toDouble(),
      exitLat: (json['exit_lat'] as num?)?.toDouble(),
      exitLng: (json['exit_lng'] as num?)?.toDouble(),
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      floors: (json['floors'] as List<dynamic>?)
              ?.map((e) => ParkingFloorModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'name': name,
      'shop_name': shopName,
      'address': address,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'is_indoor': isIndoor,
      'is_covered': isCovered,
      'entry_fee': entryFee,
      'working_hours': workingHours,
      'entrance_lat': entranceLat,
      'entrance_lng': entranceLng,
      'exit_lat': exitLat,
      'exit_lng': exitLng,
      'image_url': imageUrl,
      'rating': rating,
      'floors': floors.map((e) => ParkingFloorModel(id: e.id, name: e.name, floorLevel: e.floorLevel, sections: e.sections).toJson()).toList(),
    };
  }

  factory ParkingAreaModel.fromEntity(ParkingAreaEntity entity) {
    return ParkingAreaModel(
      id: entity.id,
      businessId: entity.businessId,
      name: entity.name,
      shopName: entity.shopName,
      address: entity.address,
      city: entity.city,
      latitude: entity.latitude,
      longitude: entity.longitude,
      isIndoor: entity.isIndoor,
      isCovered: entity.isCovered,
      entryFee: entity.entryFee,
      workingHours: entity.workingHours,
      entranceLat: entity.entranceLat,
      entranceLng: entity.entranceLng,
      exitLat: entity.exitLat,
      exitLng: entity.exitLng,
      imageUrl: entity.imageUrl,
      rating: entity.rating,
      floors: entity.floors.map((f) => ParkingFloorModel(
        id: f.id,
        name: f.name,
        floorLevel: f.floorLevel,
        sections: f.sections.map((s) => ParkingSectionModel(
          id: s.id,
          name: s.name,
          slots: s.slots,
        )).toList(),
      )).toList(),
    );
  }
}
