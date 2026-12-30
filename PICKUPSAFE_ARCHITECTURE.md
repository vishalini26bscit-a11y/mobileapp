# PickupSafe — Full-Stack System Architecture

## 1. Recommended Tech Stack

| Layer | Technology | Why |
| :--- | :--- | :--- |
| **Frontend** | **Next.js (React + TypeScript)** + Tailwind CSS | Fast SSR/SPA routing, PWA support for mobile drivers/parents, strong typing |
| **Backend API** | **Node.js (NestJS or Express + TypeScript)** | Unified TS codebase, clean REST + WebSocket (`Socket.io`) support |
| **Database** | **PostgreSQL** (+ PostGIS optional) | Strong relational integrity for custody/authorization rules & geospatial queries |
| **Cache / Pub-Sub** | **Redis** | Session/OTP TTL storage, rate limiting, WebSocket horizontal scaling (`socket.io-redis`) |
| **Real-Time** | **Socket.io (WebSockets)** | Low-latency live driver GPS streaming and instant pickup status updates |
| **Notifications** | **Firebase Cloud Messaging (FCM)** + **Twilio (SMS)** + **Resend/SendGrid (Email)** | Multi-channel delivery with SMS fallback for emergency alerts |
| **Maps / Geo** | **Mapbox GL** or **Google Maps JS API** | Live driver route, ETA calculation, and geofence arrival triggers |
| **Auth / Security** | **JWT (Access + HttpOnly Refresh Cookies)** + **Bcrypt/Argon2** | Stateless API auth with secure refresh rotation and RBAC |

```mermaid
flowchart LR
    P[Parent Web/PWA] --> API[REST API & Auth]
    T[Teacher Dashboard] --> API
    D[Driver Web/PWA] --> API
    P <--> WS[WebSocket Server]
    T <--> WS
    D <--> WS
    API --> DB[(PostgreSQL)]
    API --> R[(Redis Cache/OTP/PubSub)]
    WS --> R
    API --> N[Notification Service]
    N --> FCM[Push FCM]
    N --> SMS[Twilio SMS]
    N --> EM[Email]
```

---

## 2. Frontend Routes (Role-Based)

### Public / Auth
- `/` — Landing page & emergency overview
- `/login` — Role-aware sign-in (email/phone + password or magic link/OTP)
- `/register` — Parent / Driver onboarding (invite-code or admin-approved)
- `/forgot-password` — Password reset flow

### Parent (`/parent`)
- `/parent/dashboard` — Active emergency status, children summary, quick "Trigger Emergency Pickup" button
- `/parent/children` — Child profiles, classroom assignment, emergency medical notes
- `/parent/authorized-pickups` — Manage authorized pickup contacts (photos, ID, relationship)
- `/parent/pickups/new` — Create an emergency pickup request (select child, authorized person or driver, reason)
- `/parent/pickups/[id]/track` — Live map tracking driver ETA, pickup status timeline, one-time release code/QR

### Class Teacher (`/teacher`)
- `/teacher/dashboard` — Classroom roster with live emergency pickup queue
- `/teacher/pickups/[id]` — Verify driver/pickup identity (photo, ID, OTP/QR scan) and confirm release
- `/teacher/attendance` — Daily roll call & release log

### Driver (`/driver`)
- `/driver/dashboard` — Assigned pickup dispatches (accept/decline)
- `/driver/pickups/[id]/navigate` — Route to school, active GPS broadcast toggle, "Arrived at Gate" button, release QR/OTP display
- `/driver/history` — Completed pickups log

### School Admin (`/admin`)
- `/admin/dashboard` — School-wide emergency alert broadcast & live pickup overview
- `/admin/users` — Manage teachers, parents, and vetted drivers
- `/admin/audit-logs` — Immutable log of all authorizations, verifications, and handoffs

---

## 3. REST API Endpoints

### Auth (`/api/v1/auth`)
- `POST /auth/login` — Authenticate user; return short-lived access JWT + set HttpOnly refresh cookie
- `POST /auth/refresh` — Rotate refresh token and issue new access JWT
- `POST /auth/logout` — Revoke refresh token in Redis
- `POST /auth/otp/request` — Send verification OTP (SMS/email)
- `POST /auth/otp/verify` — Verify OTP for login or sensitive action

### Users & Children (`/api/v1`)
- `GET /me` — Current authenticated user profile & role
- `GET /children` — List children scoped by role (parent's kids, teacher's class, admin's school)
- `POST /children` — Create child profile (admin/parent)
- `GET /children/:id/authorized-pickups` — List approved pickup persons
- `POST /children/:id/authorized-pickups` — Add authorized pickup contact (parent/admin)
- `DELETE /children/:id/authorized-pickups/:contactId` — Revoke pickup authorization

### Emergency Pickup Requests (`/api/v1/pickups`)
- `POST /pickups` — Trigger emergency pickup request (`child_id`, `pickup_person_id` or `driver_id`, `reason`)
- `GET /pickups` — List active/past pickups filtered by role & status
- `GET /pickups/:id` — Full pickup details, status timeline, and live ETA
- `PATCH /pickups/:id/assign` — Assign driver / driver accepts dispatch
- `PATCH /pickups/:id/status` — Transition status (`REQUESTED` -> `DRIVER_ASSIGNED` -> `EN_ROUTE` -> `ARRIVED` -> `VERIFIED` -> `RELEASED` | `CANCELLED`)
- `POST /pickups/:id/verify-handoff` — Teacher submits driver's OTP/QR token to unlock `RELEASED` state
- `POST /pickups/:id/cancel` — Cancel request and notify all parties

### Tracking & Notifications (`/api/v1`)
- `POST /pickups/:id/location` — REST fallback for driver GPS updates (`lat`, `lng`, `heading`, `timestamp`)
- `GET /pickups/:id/location` — Latest known driver coordinates & ETA
- `POST /devices/push-token` — Register FCM push token for the current user
- `GET /notifications` — Fetch in-app notification inbox
- `PATCH /notifications/:id/read` — Mark notification as read

---

## 4. Database Schema (PostgreSQL)

- **`users`**: `id (UUID PK)`, `role (ENUM: PARENT | TEACHER | DRIVER | ADMIN)`, `full_name`, `email (UNIQUE)`, `phone (UNIQUE)`, `password_hash`, `photo_url`, `is_verified`, `created_at`
- **`schools`**: `id (UUID PK)`, `name`, `address`, `lat`, `lng`, `geofence_radius_m`
- **`classrooms`**: `id (UUID PK)`, `school_id (FK)`, `name`, `teacher_id (FK -> users.id)`
- **`children`**: `id (UUID PK)`, `classroom_id (FK)`, `full_name`, `dob`, `photo_url`, `emergency_notes`
- **`parent_child`**: `parent_id (FK)`, `child_id (FK)`, `relationship` *(composite PK)*
- **`authorized_pickups`**: `id (UUID PK)`, `child_id (FK)`, `full_name`, `phone`, `relationship`, `government_id_last4`, `photo_url`, `is_active`, `added_by (FK -> users.id)`
- **`pickup_requests`**:
  - `id (UUID PK)`, `child_id (FK)`, `requested_by (FK -> users.id)`, `driver_id (FK -> users.id, NULL)`, `authorized_pickup_id (FK, NULL)`
  - `status (ENUM: REQUESTED | DRIVER_ASSIGNED | EN_ROUTE | ARRIVED | VERIFIED | RELEASED | CANCELLED)`
  - `reason`, `priority (ENUM: NORMAL | EMERGENCY)`
  - `handoff_code_hash`, `code_expires_at`, `created_at`, `released_at`
- **`location_updates`**: `id (BIGSERIAL PK)`, `pickup_id (FK)`, `driver_id (FK)`, `lat`, `lng`, `heading`, `speed`, `recorded_at` *(indexed on `(pickup_id, recorded_at DESC)`)*
- **`notifications`**: `id (UUID PK)`, `user_id (FK)`, `pickup_id (FK, NULL)`, `channel (ENUM: PUSH | SMS | EMAIL | IN_APP)`, `title`, `body`, `status (ENUM: PENDING | SENT | FAILED)`, `read_at`, `created_at`
- **`audit_logs`**: `id (BIGSERIAL PK)`, `actor_id (FK)`, `pickup_id (FK, NULL)`, `action`, `metadata (JSONB)`, `ip_address`, `created_at` *(append-only)*

---

## 5. Authentication & Authorization Flow

1. **Login:** User submits credentials -> backend verifies password hash -> returns **15-min Access JWT** (contains `sub`, `role`, `school_id`) + **7-day HttpOnly, Secure, SameSite=Strict Refresh Cookie**.
2. **RBAC Middleware:** Every API route enforces both role (`PARENT`, `TEACHER`, `DRIVER`, `ADMIN`) and resource ownership.
3. **Dual-Factor Handoff Verification:**
   - On pickup creation, the backend generates a cryptographically random **6-digit OTP + signed QR payload**, stores its hash in `pickup_requests` (and Redis with TTL), and sends it to the **Parent** and assigned **Driver**.
   - At the school gate, the **Class Teacher** scans the QR or enters the OTP -> `POST /pickups/:id/verify-handoff` validates the code + teacher authorization + `ARRIVED` status -> atomically marks the pickup `RELEASED` and writes an immutable `audit_logs` record.

---

## 6. Real-Time Tracking Mechanism

- **Transport:** `Socket.io` over WSS, authenticated via Access JWT during handshake.
- **Rooms:**
  - `pickup:{pickupId}` — requesting **Parent**, assigned **Driver**, and child's **Class Teacher**.
  - `classroom:{classroomId}` — **Class Teacher** for incoming emergency alerts.
  - `school:{schoolId}` — **School Admins** for school-wide oversight.
- **Events:**
  - `driver:location` (Driver -> Server every 3–5 s): validates driver assignment, broadcasts `pickup:location` to `pickup:{pickupId}`, updates Redis latest-position cache, and flushes periodically to `location_updates`.
  - `pickup:status` (Server -> Room): emitted on every status transition.
  - **Geofence Auto-Arrival:** when driver GPS enters `geofence_radius_m` (e.g., 150 m), triggers an `ARRIVED` notification to teacher and parent.

---

## 7. Notification Service (Parent <-> Teacher <-> Driver)

Event-driven worker (e.g., BullMQ on Redis) with retries and escalation:

| Trigger Event | Recipients | Channels |
| :--- | :--- | :--- |
| **Emergency Pickup Requested** | Class Teacher, School Admin, Driver | Push (FCM) + SMS + In-App |
| **Driver Accepted / En Route** | Parent, Class Teacher | Push + In-App |
| **Driver Arrived (Geofence / Manual)** | Class Teacher, Parent | Push + SMS (fallback) |
| **Child Verified & Released** | Parent, School Admin | Push + SMS + Email (receipt) |
| **Request Cancelled** | All assigned parties | Push + SMS + In-App |

- **Fallback Rule:** If a Push notification isn't acknowledged/delivered within 30 seconds for `PRIORITY=EMERGENCY`, escalate automatically to **Twilio SMS**.
- **Auditability:** Every dispatch attempt and delivery status is recorded in the `notifications` table.
