import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../platform/aether/models/digital_world_models.dart';
import '../../../../platform/aether/rendering/renderable_element.dart';
import '../../domain/entities/parking_entity.dart';

/// ParkingFacilityAdapter translates feature-specific ParkingAreaEntity & ParkingFloorEntity
/// into generic platform DigitalWorld models and RenderableElements.
class ParkingFacilityAdapter {
  static DigitalWorld toDigitalWorld(ParkingAreaEntity area) {
    final levels = area.floors.map((floor) {
      final nodes = <SpatialNode>[];
      final edges = <SpatialEdge>[];

      for (var section in floor.sections) {
        for (var slot in section.slots) {
          nodes.add(
            SpatialNode(
              id: slot.id,
              x: (slot.colIndex * 65.0) + 20.0,
              y: slot.rowIndex == 0 ? 30.0 : 160.0,
              type: SpatialNodeType.parkingAsset,
              name: slot.slotNumber,
              properties: {
                'state': slot.state.name,
                'vehicleType': slot.vehicleType.name,
              },
            ),
          );
        }
      }

      final region = SpatialRegion(
        id: floor.id,
        name: floor.name,
        type: 'parkingZone',
        nodeIds: nodes.map((n) => n.id).toList(),
      );

      return FacilityLevel(
        id: floor.id,
        name: floor.name,
        levelOrder: floor.floorLevel,
        regions: [region],
        nodes: nodes,
        edges: edges,
      );
    }).toList();

    return DigitalWorld(
      id: area.id,
      name: area.name,
      worldType: 'parkingFacility',
      facilities: [
        FacilityModel(
          id: area.id,
          name: area.name,
          levels: levels,
          gateways: const [
            SpatialNode(
              id: 'gate-1',
              x: 10.0,
              y: 10.0,
              type: SpatialNodeType.gateway,
              name: 'Main Gateway 1',
            ),
          ],
        ),
      ],
    );
  }

  static List<RenderableElement> toRenderableElements(
    ParkingFloorEntity floor,
    int floorIndex,
    bool isDark,
  ) {
    final elements = <RenderableElement>[];
    final scenario = floorIndex % 4;

    switch (scenario) {
      case 1:
        // Scenario 1: EV Supercharger Hub (Level B1)
        elements.add(const RoadElement(
          id: 'road-ev',
          start: Offset(16, 110),
          end: Offset(320, 110),
          label: '⚡ EV SUPERCHARGER AISLE ━ 22KW FAST CHARGE',
        ));
        elements.add(MarkerElement(
          id: 'm-ev-hub',
          position: const Offset(20, 16),
          icon: Icons.ev_station_rounded,
          color: AppColors.accentGreen,
          label: '⚡ 100% RENEWABLE CHARGER HUB',
        ));
        elements.add(MarkerElement(
          id: 'm-lift-b1',
          position: const Offset(220, 16),
          icon: Icons.elevator_rounded,
          color: AppColors.primary,
          label: 'LIFT HUB A (HYPERMARKET) ↑',
        ));
        break;

      case 2:
        // Scenario 2: Executive VIP Zone (Level B2)
        elements.add(const RoadElement(
          id: 'road-vip',
          start: Offset(16, 110),
          end: Offset(320, 110),
          label: '★ EXECUTIVE PRIORITY LOOP ━ RESERVED ACCESS',
        ));
        elements.add(MarkerElement(
          id: 'm-vip-desk',
          position: const Offset(20, 16),
          icon: Icons.star_rounded,
          color: AppColors.accentYellow,
          label: '★ CONCIERGE & VALET DESK',
        ));
        elements.add(MarkerElement(
          id: 'm-lift-vip',
          position: const Offset(220, 16),
          icon: Icons.elevator_rounded,
          color: AppColors.primary,
          label: 'VIP EXPRESS LIFT ↑',
        ));
        break;

      case 3:
        // Scenario 3: Sky Deck Rooftop Parking (Rooftop)
        elements.add(const RoadElement(
          id: 'road-roof',
          start: Offset(16, 110),
          end: Offset(320, 110),
          label: '☀ ROOFTOP SOLAR DECK ━ CONTINUOUS LOOP',
        ));
        elements.add(MarkerElement(
          id: 'm-heli',
          position: const Offset(20, 16),
          icon: Icons.wb_sunny_rounded,
          color: AppColors.accentYellow,
          label: '☀ SOLAR CANOPY ZONE',
        ));
        elements.add(MarkerElement(
          id: 'm-skybridge',
          position: const Offset(220, 16),
          icon: Icons.directions_walk_rounded,
          color: AppColors.accentGreen,
          label: 'SKYBRIDGE TO CINEMA →',
        ));
        break;

      case 0:
      default:
        // Scenario 0: Open Surface Ground Entrance (Ground)
        elements.add(const RoadElement(
          id: 'road-main',
          start: Offset(16, 110),
          end: Offset(320, 110),
          label: 'SURFACE ENTRY CORRIDOR ━ DUAL DIRECTION',
        ));
        elements.add(MarkerElement(
          id: 'm-gate-g',
          position: const Offset(20, 16),
          icon: Icons.login_rounded,
          color: AppColors.accentGreen,
          label: 'MAIN ENTRY GATE 1 ↑',
        ));
        elements.add(MarkerElement(
          id: 'm-store-g',
          position: const Offset(220, 16),
          icon: Icons.store_rounded,
          color: AppColors.primary,
          label: 'MAIN STORE ENTRANCE →',
        ));
        break;
    }

    return elements;
  }
}
