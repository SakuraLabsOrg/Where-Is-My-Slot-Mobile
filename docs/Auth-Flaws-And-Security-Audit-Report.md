# Technical Audit & Solution Guide: User & Business Authentication

This document provides a comprehensive technical audit of the **User Authentication** and **Business Authentication** systems in **Where-Is-My-Slot**, along with detailed, production-grade **solution designs, code snippets, database schemas, and implementation architectures** for the backend engineering team.

---

## 1. Executive Summary & Severity Matrix

| # | Vulnerability / Architectural Flaw | Severity | Core Impact | Proposed Solution Summary |
|---|---|---|---|---|
| **1** | **Disjoint Auth Pipelines & Dual Identity Crisis** | 🔴 **CRITICAL** | User/Business identity split; cannot manage multiple stores or switch roles | Unified Identity & Access Management (IAM) with Multi-Tenant RBAC Memberships |
| **2** | **Insecure OTP Lifecycle & Replay Vulnerability** | 🔴 **CRITICAL** | Raw OTP passed in `/register`; no proof of validation; brute-force risk | Cryptographically signed `verification_token` + Redis rate limiter (Sliding Window) |
| **3** | **Missing Refresh Tokens & Stateless Logout** | 🟠 **HIGH** | Abrupt session drops on token expiry; JWTs cannot be revoked on logout | Dual-Token Rotation (`accessToken` 15m + `refreshToken` 30d) + Redis Revocation |
| **4** | **API Contract Schema & Hydration Collisions** | 🟠 **HIGH** | `/auth/login` vs `/business-auth/login` return different schemas; `/auth/me` crashes | Standardized response envelope + Unified `/api/v1/auth/me` profile hydration |
| **5** | **Unauthenticated User/Business Email Enumeration** | 🟡 **MEDIUM** | Public endpoints reveal if an email is registered | Generic responses + Timing attack mitigation + Protected validation endpoints |
| **6** | **Lack of Granular Role-Based Access Control (RBAC)** | 🟡 **MEDIUM** | Cannot assign staff/parking attendants without root business credentials | Membership table with Roles (`OWNER`, `MANAGER`, `OPERATOR`) & Bitwise Permissions |
| **7** | **Weak Password Policy & Unprotected Reset Flow** | 🟡 **MEDIUM** | 6-character passwords allowed; no entropy or rate-limited reset | NIST 800-63B standards (min 8 chars, complexity) + Secure OTP reset flow |

---

## 2. In-Depth Flaw Analysis & Concrete Solutions

---

### 2.1 Flaw 1: Disjoint Auth Pipelines & Dual Identity Crisis

#### The Flaw
The current backend maintains two separate registration/login pipelines:
- `/api/v1/auth/*` (User collection/table)
- `/api/v1/business-auth/*` (Business collection/table)
- Users are assigned a single, rigid enum: `role: 'USER' | 'BUSINESS' | 'SUPER_ADMIN'`.

#### Problems Caused
1. **Broken Multi-Tenancy**: A merchant owning two locations (e.g., LuLu Mall Cafe and MG Road Cafe) must register two separate email addresses.
2. **Loss of Consumer Persona**: When a user "converts" to a business account, they lose the ability to book parking slots at other facilities or favorite offers as a consumer.
3. **Frontend Code Smells**: The client is forced to check `(data['user'] ?? data['business'])` and maintain multiple token flags.

#### 💡 Solution & Implementation Blueprint
Adopt a **Unified Identity Model**:
- Every person registers as a **`User`**.
- A **`BusinessProfile`** is an organizational entity owned by or associated with Users.
- A **`BusinessMembership`** join table manages staff associations, roles, and permissions.

```mermaid
erDiagram
    USERS ||--o{ REFRESH_TOKENS : owns
    USERS ||--o{ BUSINESS_MEMBERSHIPS : has
    BUSINESS_PROFILES ||--o{ BUSINESS_MEMBERSHIPS : staff
    BUSINESS_PROFILES ||--o{ PARKING_AREAS : owns
    BUSINESS_PROFILES ||--o{ OFFERS : publishes

    USERS {
        uuid id PK
        string email UK
        string phone
        string password_hash
        string first_name
        string last_name
        string avatar_url
        boolean is_active
        timestamp created_at
    }

    BUSINESS_PROFILES {
        uuid id PK
        uuid owner_id FK
        string name
        string category
        string status "DRAFT | PENDING_APPROVAL | APPROVED | SUSPENDED"
        int onboarding_step
        jsonb metadata
    }

    BUSINESS_MEMBERSHIPS {
        uuid id PK
        uuid user_id FK
        uuid business_id FK
        string role "OWNER | MANAGER | OPERATOR | ANALYST"
        jsonb permissions
    }
```

#### Database Migration (PostgreSQL DDL)
```sql
-- 1. Unified Users Table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(30),
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    username VARCHAR(100) UNIQUE,
    avatar_url TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    is_super_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Business Profiles (Entities)
CREATE TABLE business_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    name VARCHAR(200) NOT NULL,
    shop_name VARCHAR(200),
    primary_category VARCHAR(100),
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT', -- 'DRAFT' | 'PENDING_APPROVAL' | 'APPROVED' | 'SUSPENDED'
    onboarding_step INT DEFAULT 0,
    address TEXT,
    city VARCHAR(100),
    location GEOMETRY(Point, 4326),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Business Memberships (Staff & Multi-Tenant RBAC)
CREATE TABLE business_memberships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES business_profiles(id) ON DELETE CASCADE,
    role VARCHAR(30) NOT NULL DEFAULT 'OWNER', -- 'OWNER' | 'MANAGER' | 'OPERATOR' | 'ANALYST'
    permissions JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, business_id)
);
```

---

### 2.2 Flaw 2: Insecure OTP Verification & Registration Replay

#### The Flaw
- The registration endpoint (`/api/v1/auth/register` and `/api/v1/business-auth/register`) accepts a raw 6-digit `otp` string in the request body.
- `/api/v1/auth/verify-otp` simply returns `{ message: "..." }` without generating a signed verification proof.
- No rate limiting or cooldown lock is enforced on OTP attempts.

#### Vulnerabilities
1. **Replay & Hijack**: Attackers can guess or brute-force OTP values or replay captured registration payloads.
2. **State Inconsistency**: If OTP verification happens in step 2, sending raw OTP again in step 3 requires the backend to either retain unconsumed OTP records or re-verify.

#### 💡 Solution: Signed Verification Token + Sliding Window Rate Limiting

```mermaid
sequenceDiagram
    autonumber
    actor Client as Flutter App
    participant API as Auth API
    participant Redis as Redis Cache
    participant Mail as Email Service

    Client->>API: POST /api/v1/auth/otp/send { email, purpose: "REGISTRATION" }
    API->>Redis: Check Rate Limit: rate:otp:{email} (Max 3 / 10 mins)
    alt Rate Limit Exceeded
        API-->>Client: 429 Too Many Requests { retryAfter: 420 }
    else Allowed
        API->>Redis: SET otp:{email}:{purpose} "492011" EX 300
        API->>Mail: Send 6-digit OTP email
        API-->>Client: 200 OK { cooldownSeconds: 60 }
    end

    Client->>API: POST /api/v1/auth/otp/verify { email, otp: "492011", purpose: "REGISTRATION" }
    API->>Redis: GET otp:{email}:{purpose}
    alt Invalid or Expired
        API->>Redis: INCR attempts:otp:{email}
        API-->>Client: 400 Bad Request ("Invalid verification code")
    else Valid OTP
        API->>Redis: DEL otp:{email}:{purpose}
        API->>API: Generate Signed JWT: verification_token (TTL: 15 mins)
        Note over API: Payload: { email, purpose: "REGISTRATION", verified: true }
        API-->>Client: 200 OK { verification_token: "eyJhbGci..." }
    end

    Client->>API: POST /api/v1/auth/register { verification_token, firstName, password, ... }
    API->>API: Verify signature & TTL of verification_token
    API->>API: Extract verified email directly from token payload
    API-->>Client: 201 Created { access_token, refresh_token, user }
```

#### Verification Token Generator (Node.js / TypeScript Example)
```typescript
import jwt from 'jsonwebtoken';

export function generateVerificationToken(email: string, purpose: string): string {
  return jwt.sign(
    {
      sub: email,
      purpose,
      verified: true,
      nonce: crypto.randomUUID(),
    },
    process.env.JWT_VERIFICATION_SECRET!,
    { expiresIn: '15m' }
  );
}

export function verifyRegistrationProof(token: string, expectedPurpose: string): string {
  try {
    const payload = jwt.verify(token, process.env.JWT_VERIFICATION_SECRET!) as any;
    if (payload.purpose !== expectedPurpose || !payload.verified) {
      throw new Error('Invalid verification purpose');
    }
    return payload.sub; // Returns guaranteed verified email
  } catch (err) {
    throw new UnauthorizedException('Verification token expired or invalid. Please verify OTP again.');
  }
}
```

---

### 2.3 Flaw 3: Absence of Token Refresh Mechanism & Stateless Logout

#### The Flaw
- The backend issues only a static `accessToken`.
- If set to short duration (e.g. 1 hour), active users get abruptly kicked out. If set to long duration (e.g. 30 days), stolen tokens can be used indefinitely.
- `logout()` only deletes tokens on the client device. The token remains valid on the server until it expires.

#### 💡 Solution: Dual-Token Rotation with Redis Revocation

1. **Short-Lived Access Token** (15 minutes): Contains user identity, current active business ID, and roles.
2. **Rotating Refresh Token** (30 days): Stored in database/Redis with token-family reuse detection.
3. **Blacklist / Revocation Table**: On logout, blacklist the remaining TTL of the current `accessToken` in Redis (`SET blacklist:{jti} "1" EX {ttl}`).

```mermaid
sequenceDiagram
    autonumber
    actor Client as Flutter App (Auth Interceptor)
    participant API as API Server
    participant Redis as Redis Store
    participant DB as Database

    Client->>API: Request with Expired Access Token
    API-->>Client: 401 Unauthorized (TOKEN_EXPIRED)

    Note over Client: Interceptor pauses pending requests & locks refresh Mutex
    Client->>API: POST /api/v1/auth/refresh-token { refresh_token }
    API->>DB: Find refresh token & check revoked status
    alt Token Reused or Compromised
        API->>DB: Invalidate entire token family for user!
        API-->>Client: 401 Unauthorized (SESSION_REVOKED)
    else Token Valid
        API->>DB: Revoke old refresh token, issue new refresh token (Rotation)
        API->>API: Generate new 15-min access token
        API-->>Client: 200 OK { access_token: "new...", refresh_token: "new..." }
    end
    Note over Client: Updates secure storage & retries queued requests
```

#### Token Refresh Controller Implementation
```typescript
@Post('refresh-token')
async refreshToken(@Body() dto: RefreshTokenDto) {
  const { refreshToken } = dto;
  const decoded = this.jwtService.verify(refreshToken, { secret: process.env.REFRESH_SECRET });

  const session = await this.prisma.refreshToken.findUnique({ where: { token: refreshToken } });
  if (!session || session.isRevoked) {
    // Family reuse detected: Malicious actor tried to use an old token!
    if (session) {
      await this.prisma.refreshToken.updateMany({
        where: { userId: session.userId },
        data: { isRevoked: true },
      });
    }
    throw new UnauthorizedException('Session invalidated due to suspicious activity');
  }

  // Revoke current and issue rotated pair
  await this.prisma.refreshToken.update({
    where: { id: session.id },
    data: { isRevoked: true },
  });

  const newAccessToken = this.generateAccessToken(session.userId);
  const newRefreshToken = await this.generateRefreshToken(session.userId);

  return {
    success: true,
    data: {
      access_token: newAccessToken,
      refresh_token: newRefreshToken,
    },
  };
}
```

---

### 2.4 Flaw 4: API Response Schema & Hydration Inconsistencies

#### The Flaw
- `/api/v1/auth/login` returns `{ data: { user: { ... } } }`.
- `/api/v1/business-auth/login` returns `{ data: { business: { ... } } }`.
- `GET /api/v1/auth/me` returns 404 or 403 for business tokens.

#### 💡 Solution: Standardized Response Envelope & Unified Hydration

Every authentication response must follow a strict, unified envelope format:

#### Standard Auth Response Envelope
```json
{
  "success": true,
  "data": {
    "access_token": "eyJhbGciOi...",
    "refresh_token": "eyJhbGciOi...",
    "user": {
      "id": "usr_998877",
      "email": "nadeer@offergram.com",
      "phone": "+919876543210",
      "first_name": "Nadeer",
      "last_name": "EP",
      "username": "nadeer_ep",
      "avatar_url": "https://cdn.whereslot.com/avatars/u1.jpg",
      "is_active": true,
      "businesses": [
        {
          "id": "biz_101",
          "name": "LuLu Mall Cafe & Parking",
          "shop_name": "LuLu Mall Branch",
          "category": "Restaurant",
          "role": "OWNER",
          "status": "APPROVED",
          "onboarding_step": 6,
          "permissions": ["MANAGE_PARKING", "MANAGE_OFFERS", "VIEW_ANALYTICS"]
        }
      ]
    }
  }
}
```

#### Unified `GET /api/v1/auth/me` (Profile Hydration)
- Works for **all** authenticated users regardless of whether they have 0, 1, or multiple businesses.
- Returns the complete user profile and active business memberships in a single query.

---

### 2.5 Flaw 5: Email Enumeration & Information Disclosure

#### The Flaw
Public endpoints `/api/v1/auth/check-availability` and `/api/v1/business-auth/check-email` return boolean flags indicating whether an email exists in the database. Attackers can crawl and harvest valid user and merchant emails.

#### 💡 Solution
1. **Combine Availability into Unified Rate-Limited Endpoint**:
   - `GET /api/v1/auth/check-username?username=...` (usernames are public handles and can be checked).
   - **For Email**: Remove standalone public `/check-email`. Instead, initiate the OTP flow:
     - If email exists and purpose is `REGISTRATION`, return a generic message: *"If this email is eligible, a verification code has been dispatched."*
2. **Constant-Time Comparison & Dummy Hashes**: On login failure, always hash the password even if user is not found, to prevent timing attacks.

---

### 2.6 Flaw 6: Granular Role-Based Access Control (RBAC)

#### The Flaw
The platform lacks multi-user merchant permissions. A parking facility owner cannot onboard parking attendants to manage bay statuses without sharing admin credentials.

#### 💡 Solution: Business Role & Permission Matrix

| Role | Manage Offers | Edit Business Profile | Manage Parking Layout | Toggle Live Slot States | View Financial Analytics | Manage Staff |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| **`OWNER`** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **`MANAGER`** | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| **`OPERATOR`** (Attendant) | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ |
| **`ANALYST`** | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ |

#### RBAC Middleware / Guard (NestJS Example)
```typescript
@Injectable()
export class BusinessPermissionGuard implements CanActivate {
  constructor(private reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredPerm = this.reflector.get<string>('permission', context.getHandler());
    if (!requiredPerm) return true;

    const request = context.switchToHttp().getRequest();
    const user = request.user;
    const businessId = request.headers['x-business-id'] || request.params.businessId;

    const membership = user.businesses.find((b: any) => b.id === businessId);
    if (!membership) throw new ForbiddenException('You are not a member of this business');

    if (membership.role === 'OWNER' || membership.permissions.includes(requiredPerm)) {
      return true;
    }

    throw new ForbiddenException(`Missing required permission: ${requiredPerm}`);
  }
}
```

---

## 3. Comprehensive Clean API Specifications

### 3.1 Authentication Endpoints

#### 1. Dispatch Verification OTP
- **`POST /api/v1/auth/otp/send`**
- **Rate Limit**: 3 requests / 10 minutes per IP/Email.
- **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "purpose": "REGISTRATION" // "REGISTRATION" | "PASSWORD_RESET" | "BUSINESS_ONBOARDING"
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "cooldown_seconds": 60,
      "message": "Verification code dispatched successfully."
    }
  }
  ```

---

#### 2. Validate OTP & Issue Verification Proof
- **`POST /api/v1/auth/otp/verify`**
- **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "otp": "481920",
    "purpose": "REGISTRATION"
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "verification_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
      "expires_in": 900
    }
  }
  ```

---

#### 3. Complete User Registration
- **`POST /api/v1/auth/register`**
- **Request Body**:
  ```json
  {
    "verification_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "first_name": "Nadeer",
    "last_name": "EP",
    "username": "nadeer_ep",
    "password": "SecurePassword@2026"
  }
  ```
- **Response (201 Created)**: Returns Standard Auth Response Envelope with `access_token` and `refresh_token`.

---

#### 4. User Login
- **`POST /api/v1/auth/login`**
- **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "SecurePassword@2026"
  }
  ```
- **Response (200 OK)**: Returns Standard Auth Response Envelope.

---

#### 5. Silent Token Refresh
- **`POST /api/v1/auth/refresh-token`**
- **Request Body**:
  ```json
  {
    "refresh_token": "eyJhbGciOi..."
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "access_token": "eyJhbGciOi...(new)",
      "refresh_token": "eyJhbGciOi...(rotated)"
    }
  }
  ```

---

#### 6. Profile Hydration (Get Current Me)
- **`GET /api/v1/auth/me`**
- **Auth**: `Bearer <access_token>`
- **Response (200 OK)**: Returns full `user` object with owned and member businesses.

---

#### 7. Server-Side Logout (Revocation)
- **`POST /api/v1/auth/logout`**
- **Auth**: `Bearer <access_token>`
- **Request Body**:
  ```json
  {
    "refresh_token": "eyJhbGciOi..."
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "message": "Logged out and tokens revoked successfully."
    }
  }
  ```

---

### 3.2 Business Onboarding & Multi-Tenant Management

#### 1. Create New Business Profile (Add Store)
- **`POST /api/v1/businesses`**
- **Auth**: `Bearer <access_token>` (Any authenticated user can create a business profile)
- **Request Body**:
  ```json
  {
    "name": "LuLu Hypermarket Parking",
    "primary_category": "Retail & Parking",
    "address": "Edapally, Kochi",
    "city": "Kochi",
    "latitude": 10.0209,
    "longitude": 76.3028
  }
  ```
- **Response (201 Created)**: Returns created `BusinessProfile` with status `DRAFT` and automatically grants the creator `role: 'OWNER'` in `business_memberships`.

---

#### 2. Submit Onboarding Step
- **`PUT /api/v1/businesses/:id/onboarding`**
- **Auth**: `Bearer <access_token>` (Requires `OWNER` or `MANAGER`)
- **Request Body**:
  ```json
  {
    "step": 1,
    "step_data": {
      "timings": {
        "monday": { "open": "08:00", "close": "22:00" }
      },
      "amenities": ["Parking", "WiFi", "EV Charging"]
    }
  }
  ```
- **Response (200 OK)**: Updates the draft and increments `onboarding_step`. When step 6 is completed, status transitions to `PENDING_APPROVAL`.

---

#### 3. Invite Staff Member to Business
- **`POST /api/v1/businesses/:id/members`**
- **Auth**: `Bearer <access_token>` (Requires `OWNER`)
- **Request Body**:
  ```json
  {
    "email": "attendant@offergram.com",
    "role": "OPERATOR",
    "permissions": ["TOGGLE_BAY_STATE", "SCAN_QR_PASS"]
  }
  ```

---

## 4. Frontend Flutter Client Alignment Guide

To seamlessly connect Flutter to this upgraded architecture:

1. **Update `AuthInterceptor`**:
   - Store both `accessToken` and `refreshToken` in `FlutterSecureStorage`.
   - On HTTP 401: Intercept response, trigger mutex lock, call `/api/v1/auth/refresh-token`, update stored tokens, and retry the original HTTP request transparently.
2. **Switch Active Business Header**:
   - When merchant toggles between businesses in the UI, pass `X-Business-Id: <id>` in request headers for scoped operations.
3. **Remove Dual Auth Screens**:
   - Combine `/auth/login` and `/business-auth/login` into a single, polished login screen.
   - Once logged in, if `user.businesses` is not empty, display the **"Switch to Business Dashboard"** quick toggle in the app bar/drawer.

---

## 5. Backend Implementation Checklist

- [ ] **Database Schema**: Apply migration for `users`, `business_profiles`, `business_memberships`, and `refresh_tokens`.
- [ ] **Dual JWT & Key Pair Setup**: Configure RS256 or HS256 secret keys with 15m `accessToken` and 30d `refreshToken`.
- [ ] **OTP Security**: Implement signed `verification_token` generator and consumer in registration/password reset.
- [ ] **Redis Rate Limiting**: Apply sliding-window rate limiters on `/api/v1/auth/otp/*` and `/api/v1/auth/login`.
- [ ] **Redis Blacklist**: Add logout token revocation handler.
- [ ] **Unified Hydration**: Implement `GET /api/v1/auth/me` returning user profile + business memberships array.
- [ ] **RBAC Guard**: Implement permission middleware for `OWNER`, `MANAGER`, `OPERATOR`, and `ANALYST`.
