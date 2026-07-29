# API Documentation: Business Authentication & Onboarding (Api-004)

This document provides a comprehensive reference for the **Business Authentication** and **Business Onboarding** processes. The flow is separated from regular users to facilitate a customized 6-step setup process for merchants.

**Base URL**: `http://localhost:5000` (or `https://api.whereslot.shamveelp.xyz` in production)

## General Authentication Rules
- Most protected endpoints require a Bearer token in the `Authorization` header.
- **Header Format**:
  ```
  Authorization: Bearer <your_jwt_access_token>
  ```
- Business users receive a JWT token after successful registration or login.
- Access to certain business operations requires the business to have `status: 'APPROVED'`.

---

# Part 1: Business Authentication

The Business Authentication endpoints (`/api/v1/business-auth`) handle the initial sign-up and sign-in.

### 1.1 Check Email
Checks if an email is already registered as a business account before proceeding to password and OTP setup.
- **URL**: `/api/v1/business-auth/check-email`
- **Method**: `POST`
- **Auth Required**: No
- **Request Body**:
  ```json
  {
    "email": "business@example.com"
  }
  ```
- **Response Format (Available)**: 
  ```json
  {
    "success": true,
    "data": {
      "available": true,
      "message": "Email is available"
    }
  }
  ```
- **Response Format (Taken)**: 
  ```json
  {
    "success": false,
    "error": {
      "message": "Email is already registered"
    }
  }
  ```

### 1.2 Business Register
Registers a new business account and initializes a draft profile. Requires email, password, and a valid OTP verified through the standard `/api/v1/auth/verify-otp` system.
- **URL**: `/api/v1/business-auth/register`
- **Method**: `POST`
- **Auth Required**: No
- **Request Body**:
  ```json
  {
    "email": "business@example.com",
    "password": "securepassword123",
    "otp": "123456"
  }
  ```
- **Response Format**: 
  ```json
  {
    "success": true,
    "data": {
      "accessToken": "eyJhbG...",
      "business": {
        "id": "64d...",
        "email": "business@example.com",
        "role": "BUSINESS",
        "onboardingStep": 0,
        "status": "DRAFT",
        "createdAt": "2026-07-28T00:00:00.000Z"
      }
    }
  }
  ```

### 1.3 Business Login
Standard login flow for business owners. Returns a token and business profile. If `status` is `DRAFT`, the frontend should redirect to onboarding.
- **URL**: `/api/v1/business-auth/login`
- **Method**: `POST`
- **Auth Required**: No
- **Request Body**:
  ```json
  {
    "email": "business@example.com",
    "password": "securepassword123"
  }
  ```
- **Response Format**:
  ```json
  {
    "success": true,
    "data": {
      "accessToken": "eyJhbG...",
      "business": {
        "id": "64d...",
        "email": "business@example.com",
        "role": "BUSINESS",
        "onboardingStep": 3,
        "status": "DRAFT"
      }
    }
  }
  ```

---

# Part 2: Business Onboarding & Profile

Once registered, a business must complete a 6-step onboarding process.

### 2.1 Onboard Step
Saves data for a specific onboarding step and increments the `onboardingStep` counter. If submitting step 6, the business `status` automatically transitions from `DRAFT` to `PENDING_APPROVAL`.
- **URL**: `/api/v1/businesses/onboard`
- **Method**: `POST`
- **Auth Required**: Yes (`Bearer <token>`, Role: `BUSINESS`)
- **Request Body**:
  ```json
  {
    "step": 1,
    "data": {
      "name": "My Business",
      "primaryCategory": "Restaurant"
    }
  }
  ```
  *(The `data` payload matches the requirements for the given `step` 1 to 6).*

- **Response Format**:
  ```json
  {
    "success": true,
    "data": {
      "id": "64d...",
      "email": "business@example.com",
      "name": "My Business",
      "primaryCategory": "Restaurant",
      "onboardingStep": 1,
      "status": "DRAFT"
    }
  }
  ```

### 2.2 Get My Business
Retrieves the current authenticated business profile. Used to hydrate the application state and determine dashboard/onboarding redirects.
- **URL**: `/api/v1/businesses/me`
- **Method**: `GET`
- **Auth Required**: Yes (`Bearer <token>`, Role: `BUSINESS`)
- **Response Format**:
  ```json
  {
    "success": true,
    "data": {
      "id": "64d...",
      "email": "business@example.com",
      "name": "My Business",
      "role": "BUSINESS",
      "onboardingStep": 6,
      "status": "PENDING_APPROVAL",
      "primaryCategory": "Restaurant",
      "timings": { ... },
      "amenities": ["Parking", "WiFi"]
    }
  }
  ```

### 2.3 Update My Business
Updates general business details for an approved business. (Requires `APPROVED` status).
- **URL**: `/api/v1/businesses/me`
- **Method**: `PATCH`
- **Auth Required**: Yes (`Bearer <token>`, Role: `BUSINESS`, Status: `APPROVED`)
- **Request Body**:
  *(Any field allowed in the business schema to be updated)*
  ```json
  {
    "description": "Updated description"
  }
  ```
- **Response Format**:
  ```json
  {
    "success": true,
    "data": {
      "id": "64d...",
      "description": "Updated description",
      "status": "APPROVED"
    }
  }
  ```
