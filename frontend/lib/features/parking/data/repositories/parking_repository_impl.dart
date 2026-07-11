import '../../../../core/network/network_result.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/parking_entity.dart';
import '../../domain/repositories/parking_repository.dart';

class ParkingRepositoryImpl implements ParkingRepository {
  final List<ParkingAreaEntity> _parkingAreas = [];

  ParkingRepositoryImpl() {
    _initializeMockData();
  }

  void _initializeMockData() {
    // ── Shared Floor Template Helper ──────────────────────────────────────────
    ParkingFloorEntity _basicFloor(String id, String name, int level, String sectionId, String sectionName, int slotCount) {
      return ParkingFloorEntity(
        id: id,
        name: name,
        floorLevel: level,
        sections: [
          ParkingSectionEntity(
            id: sectionId,
            name: sectionName,
            slots: List.generate(slotCount, (i) {
              final type = i % 6 == 0
                  ? ParkingVehicleType.ev
                  : i % 5 == 0
                      ? ParkingVehicleType.bike
                      : ParkingVehicleType.car;
              final state = i % 3 == 0 ? ParkingSlotState.occupied : ParkingSlotState.available;
              return ParkingSlotEntity(
                id: '$sectionId-slot-$i',
                slotNumber: '${sectionName.substring(0, 1)}${i + 1}',
                vehicleType: type,
                state: state,
                rowIndex: i ~/ 4,
                colIndex: i % 4,
              );
            }),
          ),
        ],
      );
    }

    // ── Bengaluru Listings ─────────────────────────────────────────────────────
    _parkingAreas.add(ParkingAreaEntity(
      id: 'p1',
      businessId: 'mock-biz-coffee-id',
      name: 'Slot Coffee House Parking',
      shopName: 'Slot Coffee House',
      address: '123 Brew Lane, MG Road',
      city: 'Bengaluru',
      latitude: 12.9716,
      longitude: 77.5946,
      isIndoor: true,
      isCovered: true,
      entryFee: 50.0,
      workingHours: '08:00 AM - 11:00 PM',
      entranceLat: 12.9718,
      entranceLng: 77.5948,
      exitLat: 12.9714,
      exitLng: 77.5944,
      imageUrl: 'https://images.unsplash.com/photo-1506015391300-4802dc74de2e?q=80&w=600',
      rating: 4.5,
      floors: [
        ParkingFloorEntity(
          id: 'f1',
          name: 'Floor 1',
          floorLevel: 1,
          sections: [
            ParkingSectionEntity(
              id: 'sec-a',
              name: 'Section A',
              slots: List.generate(12, (index) {
                final type = index % 4 == 0
                    ? ParkingVehicleType.ev
                    : index % 5 == 0
                        ? ParkingVehicleType.vip
                        : index % 6 == 0
                            ? ParkingVehicleType.handicap
                            : ParkingVehicleType.car;
                final state = index % 3 == 0 ? ParkingSlotState.occupied : ParkingSlotState.available;
                return ParkingSlotEntity(
                  id: 'slot-f1-a-$index',
                  slotNumber: 'F1-A${index + 1}',
                  vehicleType: type,
                  state: state,
                  rowIndex: index ~/ 4,
                  colIndex: index % 4,
                  customLabel: index == 0 ? 'VIP 1' : null,
                );
              }),
            ),
          ],
        ),
      ],
    ));

    _parkingAreas.add(ParkingAreaEntity(
      id: 'p2',
      businessId: 'mock-biz-nike-id',
      name: 'Nike Premium Parking',
      shopName: 'Nike Official Store',
      address: '320 Brigade Road',
      city: 'Bengaluru',
      latitude: 12.9720,
      longitude: 77.5930,
      isIndoor: false,
      isCovered: false,
      entryFee: 0.0,
      workingHours: '10:00 AM - 09:30 PM',
      entranceLat: 12.9722,
      entranceLng: 77.5932,
      exitLat: 12.9718,
      exitLng: 77.5928,
      imageUrl: 'https://images.unsplash.com/photo-1506015391300-4802dc74de2e?q=80&w=600',
      rating: 4.8,
      floors: [
        ParkingFloorEntity(
          id: 'f1-p2',
          name: 'Ground Level',
          floorLevel: 0,
          sections: [
            ParkingSectionEntity(
              id: 'sec-g',
              name: 'Section G',
              slots: List.generate(8, (i) => ParkingSlotEntity(
                id: 'slot-p2-g-$i',
                slotNumber: 'G-${i + 1}',
                vehicleType: i % 3 == 0 ? ParkingVehicleType.bike : ParkingVehicleType.car,
                state: i % 2 == 0 ? ParkingSlotState.available : ParkingSlotState.occupied,
                rowIndex: i ~/ 4,
                colIndex: i % 4,
              )),
            ),
          ],
        ),
      ],
    ));

    // ── Kozhikode Listings ──────────────────────────────────────────────────
    _parkingAreas.add(ParkingAreaEntity(
      id: 'koz-p1',
      businessId: 'mock-biz-hilite-koz',
      name: 'HiLite Mall Parking',
      shopName: 'HiLite Business Park',
      address: 'HiLite City, Thondayad Bypass, Kozhikode',
      city: 'Kozhikode',
      latitude: 11.2730,
      longitude: 75.8110,
      isIndoor: true,
      isCovered: true,
      entryFee: 30.0,
      workingHours: '08:00 AM - 10:00 PM',
      entranceLat: 11.2732,
      entranceLng: 75.8112,
      exitLat: 11.2728,
      exitLng: 75.8108,
      imageUrl: 'https://images.unsplash.com/photo-1486325212027-8081e485255e?q=80&w=600',
      rating: 4.6,
      floors: [
        ParkingFloorEntity(
          id: 'koz-f1',
          name: 'Floor B1',
          floorLevel: -1,
          sections: [
            ParkingSectionEntity(
              id: 'koz-sec-a',
              name: 'Zone A',
              slots: List.generate(16, (i) {
                final type = i % 6 == 0
                    ? ParkingVehicleType.ev
                    : i % 8 == 0
                        ? ParkingVehicleType.handicap
                        : ParkingVehicleType.car;
                final state = i % 4 == 0
                    ? ParkingSlotState.occupied
                    : i % 7 == 0
                        ? ParkingSlotState.reserved
                        : ParkingSlotState.available;
                return ParkingSlotEntity(
                  id: 'koz-slot-a-$i',
                  slotNumber: 'B1-A${i + 1}',
                  vehicleType: type,
                  state: state,
                  rowIndex: i ~/ 4,
                  colIndex: i % 4,
                );
              }),
            ),
          ],
        ),
        ParkingFloorEntity(
          id: 'koz-f2',
          name: 'Floor G',
          floorLevel: 0,
          sections: [
            ParkingSectionEntity(
              id: 'koz-sec-b',
              name: 'Zone B',
              slots: List.generate(10, (i) => ParkingSlotEntity(
                id: 'koz-slot-b-$i',
                slotNumber: 'G-B${i + 1}',
                vehicleType: i % 3 == 0 ? ParkingVehicleType.bike : ParkingVehicleType.car,
                state: i % 2 == 0 ? ParkingSlotState.available : ParkingSlotState.occupied,
                rowIndex: i ~/ 5,
                colIndex: i % 5,
              )),
            ),
          ],
        ),
      ],
    ));

    _parkingAreas.add(ParkingAreaEntity(
      id: 'koz-p2',
      businessId: 'mock-biz-sm-koz',
      name: 'SM Street Parking Zone',
      shopName: 'Mithai Street Market',
      address: 'Sweet Meat Street (SM Street), Kozhikode',
      city: 'Kozhikode',
      latitude: 11.2509,
      longitude: 75.7798,
      isIndoor: false,
      isCovered: false,
      entryFee: 0.0,
      workingHours: '07:00 AM - 11:00 PM',
      imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?q=80&w=600',
      rating: 4.1,
      floors: [
        _basicFloor('koz-p2-gf', 'Ground', 0, 'koz-p2-sec1', 'Open Lot', 14),
      ],
    ));

    _parkingAreas.add(ParkingAreaEntity(
      id: 'koz-p3',
      businessId: 'mock-biz-beach-koz',
      name: 'Kozhikode Beach Parking',
      shopName: 'Calicut Beach Front',
      address: 'Beach Road, Kozhikode',
      city: 'Kozhikode',
      latitude: 11.2538,
      longitude: 75.7746,
      isIndoor: false,
      isCovered: false,
      entryFee: 20.0,
      workingHours: '06:00 AM - 10:00 PM',
      imageUrl: 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=600',
      rating: 3.9,
      floors: [
        _basicFloor('koz-beach-gf', 'Ground', 0, 'koz-beach-sec1', 'Beach Lot', 20),
      ],
    ));

    // ── Kochi Listings ──────────────────────────────────────────────────────
    _parkingAreas.add(ParkingAreaEntity(
      id: 'kochi-p1',
      businessId: 'mock-biz-lulu-kochi',
      name: 'LuLu Mall Parking',
      shopName: 'LuLu International Shopping Mall',
      address: 'Edapally, NH 544, Kochi',
      city: 'Kochi',
      latitude: 10.0209,
      longitude: 76.3028,
      isIndoor: true,
      isCovered: true,
      entryFee: 40.0,
      workingHours: '09:00 AM - 11:00 PM',
      entranceLat: 10.0211,
      entranceLng: 76.3030,
      exitLat: 10.0207,
      exitLng: 76.3026,
      imageUrl: 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?q=80&w=600',
      rating: 4.7,
      floors: [
        ParkingFloorEntity(
          id: 'kochi-lulu-b2',
          name: 'Floor B2',
          floorLevel: -2,
          sections: [
            ParkingSectionEntity(
              id: 'kochi-lulu-b2-sec1',
              name: 'Zone P1',
              slots: List.generate(20, (i) {
                final type = i % 5 == 0
                    ? ParkingVehicleType.ev
                    : i % 9 == 0
                        ? ParkingVehicleType.vip
                        : ParkingVehicleType.car;
                final state = i % 3 == 0
                    ? ParkingSlotState.occupied
                    : ParkingSlotState.available;
                return ParkingSlotEntity(
                  id: 'kochi-lulu-b2-slot-$i',
                  slotNumber: 'B2-P${i + 1}',
                  vehicleType: type,
                  state: state,
                  rowIndex: i ~/ 5,
                  colIndex: i % 5,
                  customLabel: type == ParkingVehicleType.vip ? 'VIP' : null,
                );
              }),
            ),
          ],
        ),
        ParkingFloorEntity(
          id: 'kochi-lulu-b1',
          name: 'Floor B1',
          floorLevel: -1,
          sections: [
            ParkingSectionEntity(
              id: 'kochi-lulu-b1-sec1',
              name: 'Zone P2',
              slots: List.generate(18, (i) => ParkingSlotEntity(
                id: 'kochi-lulu-b1-slot-$i',
                slotNumber: 'B1-P${i + 1}',
                vehicleType: i % 4 == 0 ? ParkingVehicleType.bike : ParkingVehicleType.car,
                state: i % 2 == 0 ? ParkingSlotState.available : ParkingSlotState.occupied,
                rowIndex: i ~/ 6,
                colIndex: i % 6,
              )),
            ),
          ],
        ),
      ],
    ));

    _parkingAreas.add(ParkingAreaEntity(
      id: 'kochi-p2',
      businessId: 'mock-biz-mg-kochi',
      name: 'MG Road Parking Complex',
      shopName: 'Mahatma Gandhi Road Shopping Zone',
      address: 'MG Road, Ernakulam, Kochi',
      city: 'Kochi',
      latitude: 9.9816,
      longitude: 76.2999,
      isIndoor: false,
      isCovered: true,
      entryFee: 25.0,
      workingHours: '08:00 AM - 10:00 PM',
      imageUrl: 'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?q=80&w=600',
      rating: 4.2,
      floors: [
        _basicFloor('kochi-mg-g', 'Ground', 0, 'kochi-mg-sec1', 'Section A', 12),
      ],
    ));

    _parkingAreas.add(ParkingAreaEntity(
      id: 'kochi-p3',
      businessId: 'mock-biz-fort-kochi',
      name: 'Fort Kochi Heritage Parking',
      shopName: 'Fort Kochi Heritage Zone',
      address: 'Fort Kochi, Mattancherry, Kochi',
      city: 'Kochi',
      latitude: 9.9658,
      longitude: 76.2429,
      isIndoor: false,
      isCovered: false,
      entryFee: 0.0,
      workingHours: '06:00 AM - 09:00 PM',
      imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?q=80&w=600',
      rating: 4.4,
      floors: [
        _basicFloor('kochi-fort-g', 'Ground', 0, 'kochi-fort-sec1', 'Heritage Lot', 15),
      ],
    ));

    _parkingAreas.add(ParkingAreaEntity(
      id: 'kochi-p4',
      businessId: 'mock-biz-marine-kochi',
      name: 'Marine Drive Parking',
      shopName: 'Marine Drive Promenade',
      address: 'Marine Drive, Wellington Island, Kochi',
      city: 'Kochi',
      latitude: 9.9795,
      longitude: 76.2835,
      isIndoor: false,
      isCovered: false,
      entryFee: 15.0,
      workingHours: '05:00 AM - 11:00 PM',
      imageUrl: 'https://images.unsplash.com/photo-1502920917128-1aa500764cbd?q=80&w=600',
      rating: 4.0,
      floors: [
        _basicFloor('kochi-marine-g', 'Open Area', 0, 'kochi-marine-sec1', 'Marine Lot', 25),
      ],
    ));
  }

  @override
  Future<NetworkResult<List<ParkingAreaEntity>>> getParkingAreas(String city) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final matching = _parkingAreas.where((p) => p.city.toLowerCase() == city.toLowerCase()).toList();
    return Success(matching);
  }

  @override
  Future<NetworkResult<ParkingAreaEntity>> getParkingDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _parkingAreas.indexWhere((p) => p.id == id);
    if (index != -1) {
      return Success(_parkingAreas[index]);
    }
    return Failure(ApiException(message: 'Parking area not found', statusCode: 404));
  }

  @override
  Future<NetworkResult<ParkingAreaEntity>> saveParkingLayout(String id, List<ParkingFloorEntity> floors) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _parkingAreas.indexWhere((p) => p.id == id);
    if (index != -1) {
      final p = _parkingAreas[index];
      final updated = ParkingAreaEntity(
        id: p.id,
        businessId: p.businessId,
        name: p.name,
        shopName: p.shopName,
        address: p.address,
        city: p.city,
        latitude: p.latitude,
        longitude: p.longitude,
        isIndoor: p.isIndoor,
        isCovered: p.isCovered,
        entryFee: p.entryFee,
        workingHours: p.workingHours,
        entranceLat: p.entranceLat,
        entranceLng: p.entranceLng,
        exitLat: p.exitLat,
        exitLng: p.exitLng,
        imageUrl: p.imageUrl,
        rating: p.rating,
        floors: floors,
      );
      _parkingAreas[index] = updated;
      return Success(updated);
    }
    return Failure(ApiException(message: 'Parking area not found', statusCode: 404));
  }

  @override
  Future<NetworkResult<ParkingAreaEntity>> reserveParkingSlot(
    String areaId,
    String floorId,
    String sectionId,
    String slotId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final areaIndex = _parkingAreas.indexWhere((p) => p.id == areaId);
    if (areaIndex == -1) {
      return Failure(ApiException(message: 'Parking area not found', statusCode: 404));
    }

    final p = _parkingAreas[areaIndex];
    final updatedFloors = p.floors.map((floor) {
      if (floor.id != floorId) return floor;

      final updatedSections = floor.sections.map((section) {
        if (section.id != sectionId) return section;

        final updatedSlots = section.slots.map((slot) {
          if (slot.id != slotId) return slot;
          if (slot.state != ParkingSlotState.available) return slot;
          return slot.copyWith(state: ParkingSlotState.reserved);
        }).toList();

        return ParkingSectionEntity(id: section.id, name: section.name, slots: updatedSlots);
      }).toList();

      return ParkingFloorEntity(id: floor.id, name: floor.name, floorLevel: floor.floorLevel, sections: updatedSections);
    }).toList();

    final updatedArea = ParkingAreaEntity(
      id: p.id,
      businessId: p.businessId,
      name: p.name,
      shopName: p.shopName,
      address: p.address,
      city: p.city,
      latitude: p.latitude,
      longitude: p.longitude,
      isIndoor: p.isIndoor,
      isCovered: p.isCovered,
      entryFee: p.entryFee,
      workingHours: p.workingHours,
      entranceLat: p.entranceLat,
      entranceLng: p.entranceLng,
      exitLat: p.exitLat,
      exitLng: p.exitLng,
      imageUrl: p.imageUrl,
      rating: p.rating,
      floors: updatedFloors,
    );

    _parkingAreas[areaIndex] = updatedArea;
    return Success(updatedArea);
  }

  @override
  Future<NetworkResult<ParkingAreaEntity>> createParkingArea(ParkingAreaEntity area) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _parkingAreas.add(area);
    return Success(area);
  }

  @override
  Future<NetworkResult<ParkingAreaEntity>> updateParkingArea(ParkingAreaEntity area) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _parkingAreas.indexWhere((p) => p.id == area.id);
    if (index != -1) {
      _parkingAreas[index] = area;
      return Success(area);
    }
    return Failure(ApiException(message: 'Parking area not found', statusCode: 404));
  }

  @override
  Future<NetworkResult<void>> deleteParkingArea(String id) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _parkingAreas.removeWhere((p) => p.id == id);
    return const Success(null);
  }
}
