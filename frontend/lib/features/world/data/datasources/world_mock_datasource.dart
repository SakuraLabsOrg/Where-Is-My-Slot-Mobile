import '../../../../platform/aether/models/digital_world_models.dart';

class WorldMockDataSource {
  static final List<DigitalWorld> mockWorlds = [
    const DigitalWorld(
      id: 'w-lulu',
      name: 'LuLu International Shopping Mall',
      worldType: 'shoppingMall',
      facilities: [
        FacilityModel(
          id: 'f-lulu-main',
          name: 'Main Shopping Complex',
          gateways: [
            SpatialNode(
              id: 'gate-nh',
              x: 15,
              y: 10,
              type: SpatialNodeType.gateway,
              name: 'Gate 1 (NH Bypass Entrance)',
            ),
          ],
          levels: [
            FacilityLevel(
              id: 'fl-lulu-b2',
              name: 'Floor B2',
              levelOrder: -2,
              regions: [],
              nodes: [],
              edges: [],
            ),
          ],
        ),
      ],
    ),
    const DigitalWorld(
      id: 'w-forum',
      name: 'Forum Mall Kochi',
      worldType: 'shoppingMall',
      facilities: [],
    ),
    const DigitalWorld(
      id: 'w-airport',
      name: 'Cochin International Airport (COK)',
      worldType: 'airport',
      facilities: [],
    ),
    const DigitalWorld(
      id: 'w-aster',
      name: 'Aster Medcity Healthcare Campus',
      worldType: 'hospital',
      facilities: [],
    ),
    const DigitalWorld(
      id: 'w-infopark',
      name: 'InfoPark Technology Campus',
      worldType: 'campus',
      facilities: [],
    ),
    const DigitalWorld(
      id: 'w-marinedrive',
      name: 'Marine Drive Waterfront Promenade',
      worldType: 'promenade',
      facilities: [],
    ),
  ];

  Future<List<DigitalWorld>> getNearbyWorlds() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return mockWorlds;
  }

  Future<DigitalWorld?> getWorldById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return mockWorlds.firstWhere(
      (w) => w.id == id,
      orElse: () => mockWorlds.first,
    );
  }
}
