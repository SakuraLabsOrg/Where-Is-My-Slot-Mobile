# Technical Audit Report: Flaws & Architectural Vulnerabilities in User & Business Authentication

This report provides a comprehensive technical audit of the **User Authentication** and **Business Authentication** systems in **Where-Is-My-Slot** (frontend and backend API design). It identifies critical security vulnerabilities, data architecture flaws, lifecycle anti-patterns, and provides a unified blueprint for backend engineers.

---

## 1. Executive Summary & Severity Matrix

| # | Vulnerability / Architectural Flaw | Severity | Impact Area |
|---|---|---|---|
| **1** | **Disjoint Auth Pipelines & Dual Identity Crisis** | **CRITICAL** | Architecture, Multi-Tenancy, UX |
| **2** | **Insecure OTP Lifecycle & Replay Vulnerability** | **CRITICAL** | Security, Account Takeover |
| **3** | **Missing Refresh Token Rotation & Stateless Logout** | **HIGH** | Security, Session Resilience |
| **4** | **API Contract Schema Inconsistency & Endpoint Collisions** | **HIGH** | API Integration, Stability |
| **5** | **Unauthenticated User & Business Email Enumeration** | **MEDIUM** | Privacy, Reconnaissance |
| **6** | **Lack of Granular Role-Based Access Control (RBAC)** | **MEDIUM** | Business Operations, Delegation |
| **7** | **Weak Password Policy & Unprotected Reset Flow** | **MEDIUM** | Credential Security |

---

## 2. Detailed Flaw Breakdown

### 2.1 Critical Flaw 1: Disjoint Auth Pipelines & Dual Identity Crisis

#### The Problem:
Currently, the backend defines two separate authentication systems:
1. **User Auth**: `/api/v1/auth/*` (stores records in `users` collection/table).
2. **Business Auth**: `/api/v1/business-auth/*` (stores records in `businesses` collection/table).

Furthermore, a user role is modeled as an exclusive single enum column: `role: 'USER' | 'BUSINESS' | 'SUPER_ADMIN'`.

#### Why This Is Severely Flawed:
- **Destructive "Convert to Business" Flow**: If a normal consumer converts their account to a business, they lose their consumer profile or need to register a separate email.
- **Single Business Limitation**: A merchant cannot own or manage multiple branches (e.g. Branch A in Kochi, Branch B in Bengaluru) under one login.
- **Consumer Isolation**: A business owner is also a driver in their personal life. They cannot park at another mall or bookmark offers as a consumer without creating a second separate account.
- **Code Duplication**: Two sets of login, register, password hashing, and token issuance services run concurrently in the backend.

```mermaid
graph TD
    subgraph Current Flawed Model
        A[Registration] -->|Option 1| B[User Account: role=USER]
        A -->|Option 2| C[Business Account: role=BUSINESS]
        B -. Broken Conversion .-> C
        style B fill:#f87171,stroke:#b91c1c,color:#fff
        style C fill:#f87171,stroke:#b91c1c,color:#fff
    end

    subgraph Recommended Unified Identity Model
        D[User Identity / Credentials] --> E[Personal Profile: Consumer]
        D -->|Owns / Manages| F[Business 1: Restaurant]
        D -->|Owns / Manages| G[Business 2: Parking Facility]
        style D fill:#34d399,stroke:#059669,color:#fff
        style E fill:#60a5fa,stroke:#2563eb,color:#fff
        style F fill:#fbbf24,stroke:#d97706,color:#000
        style G fill:#fbbf24,stroke:#d97706,color:#000
    end
```

---

### 2.2 Critical Flaw 2: Insecure OTP Verification & Registration Replay

#### The Problem:
In `Api-002.md` and `Api-004-Business-Auth.md`:
1. The frontend calls `/api/v1/auth/send-otp` (sends a 6-digit code).
2. The frontend calls `/api/v1/auth/verify-otp` with `{ email, otp }`.
3. Then, `/api/v1/auth/register` again requires `{ firstName, lastName, email, password, otp }`.

#### Vulnerabilities:
1. **Raw OTP Passing in Final Payload**: Passing raw OTP strings in the register payload means either the OTP is verified twice or the backend retains unconsumed OTP states.
2. **Missing Cryptographic Verification Proof**: `/api/v1/auth/verify-otp` returns `{ message: "..." }` instead of a short-lived signed token (e.g. `verificationToken: "ey..."` valid for 10 minutes). Without this token, an attacker who intercepts the network or guesses the OTP can hijack the registration step.
3. **No Rate Limiting or Cooldown Enforcement**: There is no documented rate limiting or maximum attempt limit (e.g., 3 failed attempts = 15-minute lock), making 6-digit OTPs vulnerable to brute-force attacks.

---

### 2.3 High Flaw 3: Absence of Token Refresh Mechanism & Stateless Logout

#### The Problem:
1. The API issues only a single `accessToken` without a `refreshToken`.
2. When the `accessToken` expires:
   - The frontend `AuthInterceptor` fails with HTTP 401.
   - The user is abruptly booted to the login screen mid-operation (e.g. while booking a parking bay).
3. **Stateless Logout Vulnerability**:
   - Calling `logout()` on the client merely wipes local storage (`flutter_secure_storage`).
   - The issued JWT token remains valid on the server until its natural timestamp expiration. If a token was intercepted, it can continue to be used.

#### Recommended Fix:
- Implement dual-token authentication (`accessToken` valid for 15 mins, `refreshToken` valid for 30 days stored in HttpOnly cookies or secure storage).
- Implement Redis token blacklisting / revocation on `/api/v1/auth/logout`.

---

### 2.4 High Flaw 4: API Response Schema & Hydration Inconsistencies

#### The Problem:
Frontend repository code is currently forced to write error-prone fallback parsing:

```dart
// Actual hack from frontend/lib/features/auth/data/repositories/auth_repository_impl.dart:
final userJson = (extracted['user'] ?? extracted['business']) as Map<String, dynamic>? ?? extracted;

// Fallback when /auth/me fails for business:
if (e.statusCode == 404 || e.statusCode == 403) {
    final bizResult = await getIt<BusinessRemoteDataSource>().getMyBusiness();
    ...
}
```

#### Causes:
1. `/api/v1/auth/login` returns `{ "data": { "accessToken": "...", "user": { ... } } }`.
2. `/api/v1/business-auth/login` returns `{ "data": { "accessToken": "...", "business": { ... } } }`.
3. `GET /api/v1/auth/me` throws 404/403 for business tokens, forcing a secondary call to `GET /api/v1/businesses/me`.
4. Inconsistent attribute keys: User has `firstName`, `lastName`, `username`; Business has `name`, `primaryCategory`, `onboardingStep`.

---

### 2.5 Medium Flaw 5: User & Business Email Enumeration

#### The Problem:
The following public endpoints explicitly reveal if an email exists in the database:
- `GET /api/v1/auth/check-availability?email=user@test.com` -> `{ "available": false }`
- `POST /api/v1/business-auth/check-email` -> `{ "available": false, "message": "Email is already registered" }`

#### Security Risk:
Unauthenticated malicious actors can script queries against these endpoints to scrape which businesses or individuals are registered on the platform.

---

### 2.6 Medium Flaw 6: Lack of Granular Role-Based Access Control (RBAC)

#### The Problem:
The system only supports single-string roles: `USER`, `BUSINESS`, `SUPER_ADMIN`.

#### Operational Constraints:
- A parking facility owner cannot assign permissions to parking attendants/guards to update bay states (`occupied`/`available`) without giving them root credentials to edit business bank details, delete facilities, or modify offers.
- No support for staff tiers: `OWNER`, `MANAGER`, `OPERATOR`, `ANALYST`.

---

## 3. Recommended Unified Architecture Blueprint

To resolve these issues, the backend should adopt a **Unified Identity & Access Management (IAM)** pattern:

```mermaid
erDiagram
    USERS ||--o{ REFRESH_TOKENS : has
    USERS ||--o{ BUSINESS_MEMBERSHIPS : belongs_to
    BUSINESS_PROFILES ||--o{ BUSINESS_MEMBERSHIPS : has_staff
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
        string status "DRAFT | PENDING | APPROVED | SUSPENDED"
        int onboarding_step
        jsonb metadata
    }

    BUSINESS_MEMBERSHIPS {
        uuid id PK
        uuid user_id FK
        uuid business_id FK
        string role "OWNER | MANAGER | OPERATOR"
        string permissions
    }
```

---

## 4. Standardized Auth API Contracts

### 4.1 Unified OTP Flow

#### 1. Send OTP
- **`POST /api/v1/auth/otp/send`**
- **Rate Limit**: Max 3 requests per 5 minutes per IP/Email.
- **Request**:
  ```json
  {
    "email": "user@example.com",
    "purpose": "REGISTRATION" // "REGISTRATION" | "PASSWORD_RESET" | "LOGIN"
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "cooldown_seconds": 60,
      "message": "Verification code sent to your email"
    }
  }
  ```

#### 2. Verify OTP
- **`POST /api/v1/auth/otp/verify`**
- **Request**:
  ```json
  {
    "email": "user@example.com",
    "otp": "123456",
    "purpose": "REGISTRATION"
  }
  ```
- **Response (200 OK)**: Returns a signed `verification_token` valid for 15 minutes:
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

### 4.2 Unified Registration & Login

#### 1. Register User
- **`POST /api/v1/auth/register`**
- **Request**:
  ```json
  {
    "verification_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "first_name": "Nadeer",
    "last_name": "EP",
    "username": "nadeer_ep",
    "password": "StrongPassword@2026"
  }
  ```
- **Response (201 Created)**:
  ```json
  {
    "success": true,
    "data": {
      "access_token": "eyJhbG...",
      "refresh_token": "eyJhbG...",
      "user": {
        "id": "usr-101",
        "email": "user@example.com",
        "first_name": "Nadeer",
        "last_name": "EP",
        "username": "nadeer_ep",
        "businesses": []
      }
    }
  }
  ```

#### 2. Login
- **`POST /api/v1/auth/login`**
- **Request**:
  ```json
  {
    "email": "user@example.com",
    "password": "StrongPassword@2026"
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "access_token": "eyJhbG...",
      "refresh_token": "eyJhbG...",
      "user": {
        "id": "usr-101",
        "email": "user@example.com",
        "first_name": "Nadeer",
        "last_name": "EP",
        "username": "nadeer_ep",
        "businesses": [
          {
            "id": "biz-202",
            "name": "LuLu Mall Parking",
            "role": "OWNER",
            "status": "APPROVED",
            "onboarding_step": 6
          }
        ]
      }
    }
  }
  ```

---

### 4.3 Silent Token Refresh & Logout

#### 1. Refresh Access Token
- **`POST /api/v1/auth/refresh-token`**
- **Request**:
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

#### 2. Logout (Server-Side Revocation)
- **`POST /api/v1/auth/logout`**
- **Auth**: Bearer Token
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "message": "Session revoked successfully"
    }
  }
  ```

---

## 5. Action Items for Backend Engineer

1. **Unify Identity Model**: Consolidate `users` and `businesses` into a parent `User` with one-to-many `BusinessMembership` relations.
2. **Implement Dual JWT Tokens**: Add 15-minute `accessToken` and 30-day rotating `refreshToken`.
3. **Secure the OTP Flow**: Return signed `verification_token` from `/verify-otp` and consume it during `/register`.
4. **Implement Rate Limiting**: Apply Redis-based rate limiting on all `/auth/otp/*` and `/auth/login` endpoints (e.g. 5 attempts / 15 mins).
5. **Standardize JSON Envelope**: Ensure all endpoints return `{ "success": true, "data": { "access_token", "user" } }`.
6. **Implement Redis Token Revocation**: Add token blacklisting on logout to invalidate active JWTs immediately.
