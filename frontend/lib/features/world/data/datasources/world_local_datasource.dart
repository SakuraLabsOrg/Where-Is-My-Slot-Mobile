import '../../../../platform/aether/models/digital_world_models.dart';

class WorldLocalDataSource {
  Future<List<DigitalWorld>> getCachedWorlds() async {
    return [];
  }

  Future<void> cacheWorlds(List<DigitalWorld> worlds) async {
    // Offline caching storage
  }
}
