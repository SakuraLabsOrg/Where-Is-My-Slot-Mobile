# Project Aether — Spatial Intelligence Platform (SIP) Specification

**Architecture Version**: `AETHER-OS-GEN1`  
**Subsystem Identifiers**:
- Graph Engine: `AETHER-GRAPH-V1`
- Spatial Engine: `AETHER-SPATIAL-V1`
- Journey Engine: `AETHER-JOURNEY-V1`
- Contracts: `AETHER-CONTRACTS-V1`

---

## Platform Philosophy

Project Aether is a reusable, feature-independent **Spatial Intelligence Platform (SIP)** designed to create digital models of physical environments (**Digital Worlds**) such as shopping malls, airports, hospitals, universities, office campuses, theme parks, and smart cities.

The platform is strictly decoupled from feature domain logic. Features (such as Parking, Retail, Indoor Navigation) consume the platform through platform contracts (`contracts/`) and lightweight adapters (`adapters/`).

---

## Digital World Root Hierarchy

```
DigitalWorld (Root Environment)
  └── Facility (Physical Building or Complex)
        └── Level (Floor or Level 0, 1, 2)
              └── SpatialRegion (Zone e.g. Parking Zone, Food Court, Cinema)
                    └── SpatialNode (Generic Point e.g. gateway, parkingAsset, destination)
                          └── SpatialEdge (Graph Connection)
```

---

## Subsystem Folder Structure (`lib/platform/aether/`)

```
lib/platform/aether/
├── README.md        # Official Engineering Specification
├── architecture/    # Platform IDs & Metadata (AETHER-OS-GEN1)
├── contracts/       # Abstract Interfaces (GraphEngineContract, JourneyEngineContract)
├── models/          # Generic Models (DigitalWorld, Facility, Level, SpatialRegion, SpatialNode)
├── rendering/       # Generic RenderableElement hierarchy (RoadElement, PolygonElement)
├── events/          # AetherEventBus & Core Events
├── graph/           # AetherGraphEngine & A* Pathfinding
├── journey/         # AetherJourneyEngine & Generic JourneyStep
├── facility/        # FacilityProvider & FacilityState
└── services/        # Platform Math & Vector Projection Utilities
```

---

## Dependency Rules

1. **Platform Independence**: `lib/platform/aether/` MUST NEVER import anything from `lib/features/`.
2. **Feature Consumption**: Features consume platform abstractions via contracts.
3. **Translational Adapters**: Adapters reside inside the feature directory (`lib/features/parking/data/adapters/`) and translate feature entities into platform models.
