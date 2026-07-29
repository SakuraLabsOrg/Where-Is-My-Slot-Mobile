import '../../../../platform/aether/models/digital_world_models.dart';

abstract class WorldRepository {
  Future<List<DigitalWorld>> getNearbyDigitalWorlds();
  Future<DigitalWorld?> getDigitalWorldById(String id);
}
