# Where-Is-My-Slot: Parking Feature Backend Architecture & Workflow Specification

This document provides the complete technical specification, system workflows, database schemas, REST API contracts, concurrency controls, and real-time synchronization requirements for the **Parking Feature** of the **Where-Is-My-Slot** platform.

---

## 1. System Overview

The Parking Feature serves two distinct primary user personas:

1. **Consumer (Driver / App User):**
   - Discovers parking facilities via geo-radius search, city filters, and facility attributes (e.g. indoor, covered, free/paid).
   - Views multi-floor interactive 2D spatial maps with live bay availability.
   - Books/reserves parking slots with instant confirmation.
   - Generates digital QR-code parking passes.
   - Tracks active parking sessions with elapsed time, countdown timers, and dynamic fee calculations.
   - Uses indoor step-by-step navigation ("Find My Vehicle") from transport hubs (elevators, lobbies) to designated slots.
   - Submits crowdsourced/community parking spot reports for reward points.

2. **Business Owner (Merchant / Facility Operator):**
   - Designs and manages multi-level parking layouts with drive lanes, one-way/two-way indicators, entry/exit gates with cardinal directions, and specialized slot types (`ev`, `vip`, `bike`, `handicap`, `car`).
   - Overrides or syncs real-time bay occupancy states (`available`, `occupied`, `reserved`, `maintenance`).
   - Sets dynamic pricing structures, operating hours, and facility metadata.

```mermaid
graph TD
    subgraph Frontend Mobile Client
        A[Parking Discovery & Search] --> B[Spatial Floor Map View]
        B --> C[Slot Reservation]
        C --> D[Digital Pass & QR]
        D --> E[Active Session & Extension]
        E --> F[Indoor Guidance - Find My Vehicle]
        
        G[Business Layout Builder] --> H[Floors, Gates & Zones Config]
        H --> I[Live Bay State Controller]
        
        J[Crowdsourced Community Report]
    end

    subgraph Backend Services & Storage
        K[API Gateway / Auth Middleware]
        L[Parking Service]
        M[Reservation & Session Manager]
        N[Redis Distributed Lock & Pub/Sub]
        O[PostgreSQL + PostGIS / MongoDB]
        P[WebSocket / SSE Server]
    end

    A & B & C & G & H & I & J --> K
    K --> L & M
    M --> N
    L & M --> O
    N --> P
    P -. Real-time Slot Sync .-> B
```

---

## 2. Core Entities & Database Schema

### 2.1 Entity Relationship Diagram

```mermaid
erDiagram
    BUSINESS_PROFILE ||--o{ PARKING_AREA : owns
    PARKING_AREA ||--o{ PARKING_FLOOR : contains
    PARKING_FLOOR ||--o{ PARKING_SECTION : contains
    PARKING_SECTION ||--o{ PARKING_SLOT : contains
    USER ||--o{ PARKING_RESERVATION : creates
    PARKING_SLOT ||--o{ PARKING_RESERVATION : reserved_in
    PARKING_RESERVATION ||--|| PARKING_SESSION : transitions_to
    USER ||--o{ COMMUNITY_PARKING_REPORT : submits
```

---

### 2.2 Enumerations & Data Types

| Enum | Allowed Values |
|---|---|
| **`ParkingVehicleType`** | `car`, `bike`, `ev`, `handicap`, `vip` |
| **`ParkingSlotState`** | `available`, `occupied`, `reserved`, `maintenance` |
| **`GateDirection`** | `north`, `south`, `east`, `west` |
| **`ZoneType`** | `general`, `ev`, `vip`, `bike`, `handicap` |
| **`PricingType`** | `FREE`, `PAID`, `HOURLY`, `FLAT` |
| **`ReservationStatus`** | `PENDING`, `CONFIRMED`, `ACTIVE`, `COMPLETED`, `CANCELLED`, `EXPIRED` |
| **`ParkingSource`** | `BUSINESS`, `COMMUNITY` |
| **`FacilityStatus`** | `ACTIVE`, `PENDING_REVIEW`, `REJECTED`, `CLOSED` |

---

### 2.3 Database Schema (PostgreSQL + PostGIS Example)

```sql
-- 1. Parking Areas (Facilities)
CREATE TABLE parking_areas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES business_profiles(id) ON DELETE SET NULL,
    source VARCHAR(20) NOT NULL DEFAULT 'BUSINESS', -- 'BUSINESS' | 'COMMUNITY'
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',   -- 'ACTIVE' | 'PENDING_REVIEW' | 'REJECTED' | 'CLOSED'
    name VARCHAR(150) NOT NULL,
    shop_name VARCHAR(150) NOT NULL,
    address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    location GEOMETRY(Point, 4326) NOT NULL,
    entrance_location GEOMETRY(Point, 4326),
    exit_location GEOMETRY(Point, 4326),
    is_indoor BOOLEAN DEFAULT TRUE,
    is_covered BOOLEAN DEFAULT TRUE,
    pricing_type VARCHAR(20) DEFAULT 'PAID',
    entry_fee DECIMAL(10, 2) DEFAULT 0.00,
    hourly_rate DECIMAL(10, 2) DEFAULT 0.00,
    working_hours VARCHAR(100) DEFAULT '24/7',
    image_url TEXT,
    rating DECIMAL(2, 1) DEFAULT 5.0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_parking_areas_city ON parking_areas(LOWER(city));
CREATE INDEX idx_parking_areas_location ON parking_areas USING GIST(location);

-- 2. Parking Floors (Levels)
CREATE TABLE parking_floors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parking_area_id UUID NOT NULL REFERENCES parking_areas(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,            -- e.g. "Floor B2", "Ground Level"
    floor_level INT NOT NULL,              -- e.g. -2, -1, 0, 1
    entry_gate_label VARCHAR(100),         -- e.g. "NH Bypass Entry"
    entry_gate_direction VARCHAR(10),      -- 'north' | 'south' | 'east' | 'west'
    exit_gate_label VARCHAR(100),          -- e.g. "Exit Ramp South"
    exit_gate_direction VARCHAR(10),       -- 'north' | 'south' | 'east' | 'west'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_parking_floors_area ON parking_floors(parking_area_id);

-- 3. Parking Sections (Zones / Drive Lanes)
CREATE TABLE parking_sections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    floor_id UUID NOT NULL REFERENCES parking_floors(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,           -- e.g. "Lane A", "Zone EV"
    zone_type VARCHAR(20) DEFAULT 'general', -- 'general' | 'ev' | 'vip' | 'bike' | 'handicap'
    lane_count INT DEFAULT 1,
    slots_per_side INT DEFAULT 10,
    is_two_way BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_parking_sections_floor ON parking_sections(floor_id);

-- 4. Parking Slots (Bays)
CREATE TABLE parking_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    section_id UUID NOT NULL REFERENCES parking_sections(id) ON DELETE CASCADE,
    slot_number VARCHAR(30) NOT NULL,      -- e.g. "B2-A01", "G-12"
    vehicle_type VARCHAR(20) NOT NULL DEFAULT 'car',
    state VARCHAR(20) NOT NULL DEFAULT 'available', -- 'available' | 'occupied' | 'reserved' | 'maintenance'
    row_index INT NOT NULL DEFAULT 0,
    col_index INT NOT NULL DEFAULT 0,
    custom_label VARCHAR(50),             -- e.g. "VIP 1", "Fast Charger"
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_parking_slots_section ON parking_slots(section_id);
CREATE INDEX idx_parking_slots_state ON parking_slots(state);

-- 5. Reservations & Sessions
CREATE TABLE parking_reservations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    parking_area_id UUID NOT NULL REFERENCES parking_areas(id) ON DELETE CASCADE,
    slot_id UUID NOT NULL REFERENCES parking_slots(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL DEFAULT 'CONFIRMED', -- 'PENDING' | 'CONFIRMED' | 'ACTIVE' | 'COMPLETED' | 'CANCELLED' | 'EXPIRED'
    vehicle_registration_no VARCHAR(30),
    qr_code_token TEXT NOT NULL,
    reserved_from TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    reserved_until TIMESTAMP WITH TIME ZONE NOT NULL,
    check_in_time TIMESTAMP WITH TIME ZONE,
    check_out_time TIMESTAMP WITH TIME ZONE,
    total_fee DECIMAL(10, 2) DEFAULT 0.00,
    payment_status VARCHAR(20) DEFAULT 'PENDING',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_parking_reservations_user ON parking_reservations(user_id);
CREATE INDEX idx_parking_reservations_status ON parking_reservations(status);
```

---

## 3. End-to-End Workflows

### 3.1 Consumer Workflow: Discovery, Floor Map & Reservation

```mermaid
sequenceDiagram
    autonumber
    actor User as Flutter Client (User)
    participant API as Backend Gateway
    participant Redis as Redis (Locks & Cache)
    participant DB as PostgreSQL
    participant WS as WebSocket Server

    User->>API: GET /api/v1/parking/search?city=Kochi&isIndoor=true
    API->>DB: Query parking_areas with spatial filters & live slot counts
    DB-->>API: List of facilities with aggregated counts
    API-->>User: 200 OK (List of Parking Areas)

    User->>API: GET /api/v1/parking/:id
    API->>DB: Query complete nested tree (Floors -> Sections -> Slots)
    DB-->>API: Full layout hierarchy with live slot states
    API-->>User: 200 OK (ParkingArea details)

    User->>API: POST /api/v1/parking/:id/reserve (slotId, duration)
    API->>Redis: SET lock:slot:{slotId} NX PX 5000 (Acquire Mutex)
    alt Slot is already occupied / reserved
        Redis-->>API: Lock acquired but slot state != 'available' in DB
        API->>Redis: DEL lock:slot:{slotId}
        API-->>User: 409 Conflict ("Slot is no longer available")
    else Slot is Available
        API->>DB: UPDATE parking_slots SET state = 'reserved' WHERE id = slotId
        API->>DB: INSERT INTO parking_reservations (...)
        API->>Redis: DEL lock:slot:{slotId}
        API->>Redis: PUBLISH parking:events:update { areaId, slotId, state: 'reserved' }
        Redis-->>WS: Broadcast to connected clients
        WS-->>User: Real-time update emitted to other active viewers
        API-->>User: 201 Created (Reservation + QR Pass payload)
    end
```

---

### 3.2 Active Parking Session & Indoor Guidance Workflow

```mermaid
sequenceDiagram
    autonumber
    actor User as Flutter Client (User)
    participant API as Backend Gateway
    participant DB as PostgreSQL

    Note over User, API: Vehicle arrives at facility (Operator scans QR or Auto-Checkin)
    User->>API: POST /api/v1/parking/sessions/:reservationId/check-in
    API->>DB: UPDATE reservations SET status = 'ACTIVE', check_in_time = NOW()
    API->>DB: UPDATE parking_slots SET state = 'occupied' WHERE id = slotId
    API-->>User: 200 OK (Active Session started)

    User->>API: GET /api/v1/parking/sessions/active
    API->>DB: Fetch active session, compute elapsed_seconds, remaining_seconds, and total_fee
    API-->>User: 200 OK (Active Session DTO)

    User->>API: POST /api/v1/parking/sessions/:id/extend { additionalMinutes: 60 }
    API->>DB: Extend reserved_until, recalculate fee
    API-->>User: 200 OK (Updated Session)

    User->>API: GET /api/v1/parking/:id/navigation-plan?slotId=...&startNode=elevator-1
    API-->>User: 200 OK (Turn-by-turn indoor routing steps)
```

---

## 4. API Endpoints Specification

### 4.1 Consumer APIs

#### 1. Search / List Parking Areas
- **Endpoint**: `GET /api/v1/parking/search`
- **Auth**: Optional
- **Query Parameters**:
  - `city` (string, optional): Filter by city name (e.g. `Kochi`, `Bengaluru`).
  - `latitude` (float, optional): User's current latitude.
  - `longitude` (float, optional): User's current longitude.
  - `radius` (float, optional, default: `5000`): Radius in meters.
  - `isIndoor` (boolean, optional): Filter indoor facilities.
  - `isCovered` (boolean, optional): Filter covered facilities.
  - `pricingType` (string, optional): `FREE` or `PAID`.
  - `query` (string, optional): Search keyword matching facility name, shop name, or address.
- **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": [
    {
      "id": "p1",
      "business_id": "biz-101",
      "name": "LuLu Mall Parking Complex",
      "shop_name": "LuLu International Shopping Mall",
      "address": "Edapally, NH 544, Kochi",
      "city": "Kochi",
      "latitude": 10.0209,
      "longitude": 76.3028,
      "is_indoor": true,
      "is_covered": true,
      "entry_fee": 40.0,
      "working_hours": "09:00 AM - 11:00 PM",
      "entrance_lat": 10.0211,
      "entrance_lng": 76.3030,
      "exit_lat": 10.0207,
      "exit_lng": 76.3026,
      "image_url": "https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?q=80&w=600",
      "rating": 4.7,
      "total_slots": 160,
      "available_slots": 52,
      "floors_count": 2
    }
  ]
}
```

---

#### 2. Get Parking Details (Full Spatial Layout)
- **Endpoint**: `GET /api/v1/parking/:id`
- **Auth**: Optional
- **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "id": "p1",
    "business_id": "biz-101",
    "name": "LuLu Mall Parking Complex",
    "shop_name": "LuLu International Shopping Mall",
    "address": "Edapally, NH 544, Kochi",
    "city": "Kochi",
    "latitude": 10.0209,
    "longitude": 76.3028,
    "is_indoor": true,
    "is_covered": true,
    "entry_fee": 40.0,
    "working_hours": "09:00 AM - 11:00 PM",
    "entrance_lat": 10.0211,
    "entrance_lng": 76.3030,
    "exit_lat": 10.0207,
    "exit_lng": 76.3026,
    "image_url": "https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?q=80&w=600",
    "rating": 4.7,
    "floors": [
      {
        "id": "floor-b2",
        "name": "Floor B2",
        "floor_level": -2,
        "entry_gate_label": "NH Bypass Entry",
        "entry_gate_direction": "north",
        "exit_gate_label": "Exit Ramp South",
        "exit_gate_direction": "south",
        "sections": [
          {
            "id": "sec-lane-a",
            "name": "Lane A",
            "zone_type": "general",
            "lane_count": 1,
            "slots_per_side": 10,
            "is_two_way": true,
            "slots": [
              {
                "id": "slot-b2-a01",
                "slot_number": "A1",
                "vehicle_type": "handicap",
                "state": "available",
                "row_index": 0,
                "col_index": 0,
                "custom_label": null
              },
              {
                "id": "slot-b2-a02",
                "slot_number": "A2",
                "vehicle_type": "car",
                "state": "occupied",
                "row_index": 0,
                "col_index": 1,
                "custom_label": null
              }
            ]
          }
        ]
      }
    ]
  }
}
```

---

#### 3. Reserve Parking Slot
- **Endpoint**: `POST /api/v1/parking/:id/reserve`
- **Auth**: Required (`USER`)
- **Request Body**:
```json
{
  "floor_id": "floor-b2",
  "section_id": "sec-lane-a",
  "slot_id": "slot-b2-a01",
  "vehicle_type": "car",
  "vehicle_registration_no": "KL-07-CD-9988",
  "expected_duration_minutes": 120
}
```
- **Success Response (201 Created)**:
```json
{
  "success": true,
  "message": "Slot reserved successfully",
  "data": {
    "reservation_id": "res-554433",
    "area_id": "p1",
    "area_name": "LuLu Mall Parking Complex",
    "floor_name": "Floor B2",
    "slot_number": "A1",
    "fee": 40.0,
    "qr_code_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "status": "CONFIRMED",
    "reserved_from": "2026-08-24T22:30:00Z",
    "reserved_until": "2026-08-25T00:30:00Z"
  }
}
```
- **Error Responses**:
  - `409 Conflict`: `{"success": false, "message": "Selected slot is already reserved or occupied"}`
  - `404 Not Found`: `{"success": false, "message": "Parking area or slot does not exist"}`

---

#### 4. Get Active Parking Session
- **Endpoint**: `GET /api/v1/parking/sessions/active`
- **Auth**: Required (`USER`)
- **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "session_id": "res-554433",
    "area_id": "p1",
    "area_name": "LuLu International Mall",
    "floor_name": "Floor B2",
    "slot_number": "B2-18",
    "status": "PARKED",
    "entry_time": "2026-08-24T22:30:00Z",
    "elapsed_seconds": 5050,
    "remaining_seconds": 2150,
    "fee": 25.0
  }
}
```

---

#### 5. Extend Parking Session
- **Endpoint**: `POST /api/v1/parking/sessions/:id/extend`
- **Auth**: Required (`USER`)
- **Request Body**:
```json
{
  "additional_minutes": 60
}
```
- **Success Response (200 OK)**:
```json
{
  "success": true,
  "message": "Session extended by 60 minutes",
  "data": {
    "session_id": "res-554433",
    "new_reserved_until": "2026-08-25T01:30:00Z",
    "additional_fee": 20.0,
    "total_fee": 45.0
  }
}
```

---

#### 6. Get Indoor Navigation Steps ("Find My Vehicle")
- **Endpoint**: `GET /api/v1/parking/:id/navigation-plan`
- **Auth**: Optional / Required
- **Query Parameters**:
  - `slot_id` (string, required): e.g. `slot-b2-a01`
  - `destination` (string, optional, default: `Hypermarket`): e.g. `Elevator Hub 1`, `Main Exit`
- **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "plan_id": "plan-nav-101",
    "start_gateway_id": "gate-1",
    "target_destination_id": "Hypermarket",
    "total_estimated_seconds": 240,
    "steps": [
      {
        "id": "step-1",
        "title": "Enter via Main Gateway 1 (NH Bypass)",
        "description": "Optimal entrance closest to Hypermarket",
        "step_type": "gateway",
        "node_id": "gate-1"
      },
      {
        "id": "step-2",
        "title": "Follow Main Corridor Lane A",
        "description": "Drive 80m northbound following yellow arrows",
        "step_type": "route",
        "node_id": "lane-1"
      },
      {
        "id": "step-3",
        "title": "Park in Reserved Bay B2-18",
        "description": "Secure vehicle in designated asset space",
        "step_type": "destination",
        "node_id": "slot-b2-18"
      },
      {
        "id": "step-4",
        "title": "Walk to Hypermarket Entrance",
        "description": "35m walk via Elevator Hub 1",
        "step_type": "transportHub",
        "node_id": "lift-1"
      }
    ]
  }
}
```

---

#### 7. Get Parking History
- **Endpoint**: `GET /api/v1/parking/history`
- **Auth**: Required (`USER`)
- **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": [
    {
      "id": "res-554433",
      "place": "LuLu International Mall",
      "slot": "B2-18",
      "date": "Today, 02:15 PM",
      "fee": "₹25",
      "status": "Active"
    },
    {
      "id": "res-112233",
      "place": "Forum Mall Kochi",
      "slot": "P1-04",
      "date": "Yesterday",
      "fee": "₹30",
      "status": "Completed"
    }
  ]
}
```

---

#### 8. Submit Crowdsourced Community Parking
- **Endpoint**: `POST /api/v1/parking/community`
- **Auth**: Required (`USER`)
- **Request Body**:
```json
{
  "name": "Marine Drive Promenade Open Parking",
  "address": "Shanmugham Rd, Marine Drive, Kochi",
  "city": "Kochi",
  "latitude": 9.9795,
  "longitude": 76.2835,
  "pricing_type": "FREE",
  "entry_fee": 0.0,
  "is_indoor": false,
  "is_covered": false,
  "estimated_slots": 40,
  "features": ["Open Lot", "Two Wheeler Zone"],
  "image_url": "https://images.unsplash.com/photo-1502920917128-1aa500764cbd?q=80&w=600"
}
```
- **Success Response (201 Created)**: Returns created parking object with status `PENDING_REVIEW` and user reward points.

---

### 4.2 Business Owner APIs

#### 1. Get Managed Parking Areas
- **Endpoint**: `GET /api/v1/parking/business/me`
- **Auth**: Required (`BUSINESS` / `ADMIN`)
- **Success Response (200 OK)**: Returns array of parking facilities owned by the business.

---

#### 2. Create / Register Parking Facility
- **Endpoint**: `POST /api/v1/parking/business`
- **Auth**: Required (`BUSINESS` / `ADMIN`)
- **Request Body**:
```json
{
  "name": "New Area Layout",
  "shop_name": "Slot Coffee House",
  "address": "Central Mall Floor 3, MG Road",
  "city": "Bengaluru",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "is_indoor": true,
  "is_covered": true,
  "entry_fee": 30.0,
  "working_hours": "10:00 AM - 10:00 PM"
}
```

---

#### 3. Save / Update Full Spatial Layout (Layout Builder)
- **Endpoint**: `PUT /api/v1/parking/business/:id/layout`
- **Auth**: Required (`BUSINESS` / `ADMIN`)
- **Request Body**:
```json
{
  "name": "LuLu Mall Parking Complex",
  "entry_fee": 40.0,
  "working_hours": "09:00 AM - 11:00 PM",
  "is_indoor": true,
  "is_covered": true,
  "floors": [
    {
      "id": "floor-b2",
      "name": "Floor B2",
      "floor_level": -2,
      "entry_gate_label": "NH Bypass Entry",
      "entry_gate_direction": "north",
      "exit_gate_label": "Exit Ramp South",
      "exit_gate_direction": "south",
      "sections": [
        {
          "id": "sec-lane-a",
          "name": "Lane A",
          "zone_type": "general",
          "lane_count": 1,
          "slots_per_side": 10,
          "is_two_way": true,
          "slots": [
            {
              "id": "slot-b2-a01",
              "slot_number": "A1",
              "vehicle_type": "handicap",
              "state": "available",
              "row_index": 0,
              "col_index": 0,
              "custom_label": null
            }
          ]
        }
      ]
    }
  ]
}
```
- **Success Response (200 OK)**: Returns the persisted layout entity.

---

#### 4. Update Real-Time Bay State (Operator / Sensor Override)
- **Endpoint**: `PATCH /api/v1/parking/business/:id/slots/:slotId/state`
- **Auth**: Required (`BUSINESS` / `ADMIN` / `OPERATOR`)
- **Request Body**:
```json
{
  "state": "occupied" // "available" | "occupied" | "reserved" | "maintenance"
}
```
- **Success Response (200 OK)**: Returns updated slot object and triggers WebSocket event broadcast.

---

#### 5. Delete Parking Facility
- **Endpoint**: `DELETE /api/v1/parking/business/:id`
- **Auth**: Required (`BUSINESS` / `ADMIN`)
- **Success Response (200 OK)**: `{"success": true, "message": "Parking area deleted successfully"}`

---

## 5. Real-Time Synchronization & Concurrency Control

### 5.1 Concurrency & Double-Booking Prevention (Redis Lock)

To prevent simultaneous checkout race conditions:

1. When a user calls `POST /api/v1/parking/:id/reserve`, the backend executes:
   ```
   SET lock:slot:{slotId} {userId} NX PX 5000
   ```
2. If `lock` is not acquired within 500ms, fail fast with HTTP `409 Conflict`.
3. Within a database transaction:
   - Check if `parking_slots.state == 'available'`.
   - If yes: update to `'reserved'`, insert `parking_reservations`, and commit.
   - If no: rollback and return `409 Conflict`.
4. Release the Redis lock via Lua script:
   ```lua
   if redis.call("get", KEYS[1]) == ARGV[1] then
       return redis.call("del", KEYS[1])
   else
       return 0
   end
   ```

---

### 5.2 Live WebSocket / SSE Protocol

- **Connection Endpoint**: `wss://api.where-is-my-slot.com/ws/parking?areaId={areaId}`
- **Channel**: `parking:area:{areaId}`
- **Event: `SLOT_STATE_CHANGED`**:
```json
{
  "event": "SLOT_STATE_CHANGED",
  "area_id": "p1",
  "floor_id": "floor-b2",
  "section_id": "sec-lane-a",
  "slot_id": "slot-b2-a01",
  "new_state": "occupied",
  "timestamp": 1756059600000
}
```
- **Client Handling**: The Flutter client listens to this stream and updates the spatial canvas slot color/state instantly without refreshing the screen.

---

## 6. Implementation Checklist for Backend Engineer

- [ ] **Database Setup**: Execute DDL scripts for `parking_areas`, `parking_floors`, `parking_sections`, `parking_slots`, and `parking_reservations` with PostGIS extensions.
- [ ] **Spatial Search API**: Implement `GET /api/v1/parking/search` with PostGIS `ST_DWithin` and city indexing.
- [ ] **Layout Tree API**: Implement `GET /api/v1/parking/:id` with optimized single-query JOIN or aggregation for nested floors, sections, and slots.
- [ ] **Reservation & Locking**: Implement Redis distributed lock and reservation lifecycle (`CONFIRMED` -> `ACTIVE` -> `COMPLETED`).
- [ ] **QR Pass Token Generation**: Implement secure JWT/signed token generation containing `{reservationId, slotId, userId, validUntil}` for gate verification.
- [ ] **Business Layout Builder API**: Implement `PUT /api/v1/parking/business/:id/layout` to handle transactional upserts for full multi-floor spatial hierarchies.
- [ ] **WebSocket Broadcast**: Integrate Redis Pub/Sub with WebSocket server to broadcast real-time bay state transitions.
