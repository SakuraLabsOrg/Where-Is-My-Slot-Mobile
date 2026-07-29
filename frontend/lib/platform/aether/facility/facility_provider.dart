import '../contracts/platform_contracts.dart';
import '../models/digital_world_models.dart';
import '../events/aether_event_bus.dart';

class FacilityProvider implements FacilityProviderContract {
  DigitalWorld? _activeWorld;

  @override
  DigitalWorld? get activeDigitalWorld => _activeWorld;

  @override
  Future<DigitalWorld> loadDigitalWorld(String facilityId) async {
    // Generates generic Spatial World container
    final world = DigitalWorld(
      id: facilityId,
      name: 'Digital World ($facilityId)',
      worldType: 'shoppingMall',
      facilities: [
        FacilityModel(
          id: facilityId,
          name: 'Main Complex',
          gateways: const [
            SpatialNode(
              id: 'gate-1',
              x: 10,
              y: 10,
              type: SpatialNodeType.gateway,
              name: 'Main Gateway 1',
            ),
          ],
          levels: const [
            FacilityLevel(
              id: 'lvl-1',
              name: 'Level 1',
              levelOrder: 0,
              regions: [],
              nodes: [],
              edges: [],
            ),
          ],
        ),
      ],
    );

    _activeWorld = world;
    AetherEventBus().fire(FacilityLoadedEvent(facilityId: facilityId, facilityName: world.name));
    return world;
  }
}
