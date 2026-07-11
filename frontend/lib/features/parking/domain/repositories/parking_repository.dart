import '../../../../core/network/network_result.dart';
import '../entities/parking_entity.dart';

abstract class ParkingRepository {
  Future<NetworkResult<List<ParkingAreaEntity>>> getParkingAreas(String city);
  Future<NetworkResult<ParkingAreaEntity>> getParkingDetails(String id);
  Future<NetworkResult<ParkingAreaEntity>> saveParkingLayout(String id, List<ParkingFloorEntity> floors);
  Future<NetworkResult<ParkingAreaEntity>> reserveParkingSlot(
    String areaId,
    String floorId,
    String sectionId,
    String slotId,
  );
  Future<NetworkResult<ParkingAreaEntity>> createParkingArea(ParkingAreaEntity area);
  Future<NetworkResult<ParkingAreaEntity>> updateParkingArea(ParkingAreaEntity area);
  Future<NetworkResult<void>> deleteParkingArea(String id);
}
