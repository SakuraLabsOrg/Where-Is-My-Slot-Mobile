import '../models/digital_world_models.dart';
import '../journey/journey_step.dart';

abstract class GraphEngineContract {
  List<SpatialNode> findShortestPath({
    required FacilityLevel level,
    required String startNodeId,
    required String targetNodeId,
  });
}

abstract class JourneyEngineContract {
  JourneyPlan planJourney({
    required DigitalWorld digitalWorld,
    required String startGatewayId,
    required String targetDestinationId,
  });

  JourneyPlan planReturnJourney({
    required DigitalWorld digitalWorld,
    required String currentDestinationId,
    required String targetAssetId,
  });
}

abstract class FacilityProviderContract {
  Future<DigitalWorld> loadDigitalWorld(String facilityId);
  DigitalWorld? get activeDigitalWorld;
}
