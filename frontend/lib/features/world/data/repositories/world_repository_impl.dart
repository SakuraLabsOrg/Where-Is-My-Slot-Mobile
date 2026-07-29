import '../../../../core/config/app_environment.dart';
import '../../../../platform/aether/models/digital_world_models.dart';
import '../../domain/repositories/world_repository.dart';
import '../datasources/world_mock_datasource.dart';
import '../datasources/world_remote_datasource.dart';
import '../datasources/world_local_datasource.dart';

class WorldRepositoryImpl implements WorldRepository {
  final WorldMockDataSource mockSource;
  final WorldRemoteDataSource remoteSource;
  final WorldLocalDataSource localSource;

  WorldRepositoryImpl({
    required this.mockSource,
    required this.remoteSource,
    required this.localSource,
  });

  @override
  Future<List<DigitalWorld>> getNearbyDigitalWorlds() async {
    if (AppEnvironment.isMock) {
      return mockSource.getNearbyWorlds();
    }
    return remoteSource.getNearbyWorlds();
  }

  @override
  Future<DigitalWorld?> getDigitalWorldById(String id) async {
    if (AppEnvironment.isMock) {
      return mockSource.getWorldById(id);
    }
    return remoteSource.getWorldById(id);
  }
}
