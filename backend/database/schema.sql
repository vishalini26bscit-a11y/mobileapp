-- PickupSafe Backend Database Schema (PostgreSQL)
-- Entities: users, children, emergency_pickup_plans, authorized_pickups,
--           pickup_drop_logs, tracking_events, safety_checklists,
--           completed_trainings, notification_history

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- Enums
-- ============================================================

CREATE TYPE user_role AS ENUM ('PARENT', 'CLASS_TEACHER', 'DRIVER', 'ADMIN');
CREATE TYPE plan_status AS ENUM ('ACTIVE', 'PAUSED', 'ARCHIVED');
CREATE TYPE pickup_action_type AS ENUM ('PICKUP', 'DROP_OFF');
CREATE TYPE pickup_log_status AS ENUM (
  'REQUESTED',
  'DRIVER_ASSIGNED',
  'EN_ROUTE',
  'ARRIVED',
  'VERIFIED',
  'COMPLETED',
  'CANCELLED'
);
CREATE TYPE tracking_event_type AS ENUM (
  'GPS_UPDATE',
  'DISPATCH_ACCEPTED',
  'EN_ROUTE',
  'GEOFENCE_ARRIVAL',
  'MANUAL_ARRIVAL',
  'HANDOFF_VERIFIED',
  'CANCELLED'
);
CREATE TYPE notification_channel AS ENUM ('PUSH', 'SMS', 'EMAIL', 'IN_APP');
CREATE TYPE notification_status AS ENUM ('PENDING', 'SENT', 'DELIVERED', 'FAILED');

-- ============================================================
-- Helper trigger for updated_at
-- ============================================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- 1. users
-- ============================================================

CREATE TABLE users (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  role            user_role NOT NULL,
  full_name       VARCHAR(150) NOT NULL,
  email           VARCHAR(255) NOT NULL UNIQUE,
  phone           VARCHAR(30) UNIQUE,
  password_hash   TEXT NOT NULL,
  photo_url       TEXT,
  is_verified     BOOLEAN NOT NULL DEFAULT FALSE,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_role ON users (role);

CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 2. children
-- ============================================================

CREATE TABLE children (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  class_teacher_id  UUID REFERENCES users(id) ON DELETE SET NULL,
  full_name         VARCHAR(150) NOT NULL,
  date_of_birth     DATE,
  classroom_name    VARCHAR(100),
  grade_level       VARCHAR(50),
  photo_url         TEXT,
  medical_notes     TEXT,
  emergency_notes   TEXT,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_children_parent ON children (parent_id);
CREATE INDEX idx_children_teacher ON children (class_teacher_id);

CREATE TRIGGER trg_children_updated_at
BEFORE UPDATE ON children
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 3. emergency_pickup_plans
-- ============================================================

CREATE TABLE emergency_pickup_plans (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id              UUID NOT NULL REFERENCES children(id) ON DELETE CASCADE,
  created_by_user_id    UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  default_driver_id     UUID REFERENCES users(id) ON DELETE SET NULL,
  plan_name             VARCHAR(150) NOT NULL,
  status                plan_status NOT NULL DEFAULT 'ACTIVE',
  priority_order        INT NOT NULL DEFAULT 1,
  pickup_location       TEXT,
  special_instructions  TEXT,
  requires_otp          BOOLEAN NOT NULL DEFAULT TRUE,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_plans_child ON emergency_pickup_plans (child_id);
CREATE INDEX idx_plans_status ON emergency_pickup_plans (status);

CREATE TRIGGER trg_plans_updated_at
BEFORE UPDATE ON emergency_pickup_plans
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 4. authorized_pickups
-- ============================================================

CREATE TABLE authorized_pickups (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id            UUID NOT NULL REFERENCES children(id) ON DELETE CASCADE,
  plan_id             UUID REFERENCES emergency_pickup_plans(id) ON DELETE SET NULL,
  added_by_user_id    UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  linked_user_id      UUID REFERENCES users(id) ON DELETE SET NULL,
  full_name           VARCHAR(150) NOT NULL,
  relationship        VARCHAR(80) NOT NULL,
  phone               VARCHAR(30) NOT NULL,
  email               VARCHAR(255),
  government_id_last4 VARCHAR(4),
  photo_url           TEXT,
  is_active           BOOLEAN NOT NULL DEFAULT TRUE,
  valid_until         TIMESTAMPTZ,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_authorized_pickups_child ON authorized_pickups (child_id);
CREATE INDEX idx_authorized_pickups_plan ON authorized_pickups (plan_id);

CREATE TRIGGER trg_authorized_pickups_updated_at
BEFORE UPDATE ON authorized_pickups
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 5. pickup_drop_logs
-- ============================================================

CREATE TABLE pickup_drop_logs (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id              UUID NOT NULL REFERENCES children(id) ON DELETE CASCADE,
  plan_id               UUID REFERENCES emergency_pickup_plans(id) ON DELETE SET NULL,
  authorized_pickup_id  UUID REFERENCES authorized_pickups(id) ON DELETE SET NULL,
  requested_by_id       UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  driver_id             UUID REFERENCES users(id) ON DELETE SET NULL,
  verified_by_id        UUID REFERENCES users(id) ON DELETE SET NULL,
  action_type           pickup_action_type NOT NULL DEFAULT 'PICKUP',
  status                pickup_log_status NOT NULL DEFAULT 'REQUESTED',
  reason                TEXT,
  handoff_code_hash     TEXT,
  code_expires_at       TIMESTAMPTZ,
  verified_at           TIMESTAMPTZ,
  completed_at          TIMESTAMPTZ,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_pickup_logs_child ON pickup_drop_logs (child_id, created_at DESC);
CREATE INDEX idx_pickup_logs_driver ON pickup_drop_logs (driver_id, status);
CREATE INDEX idx_pickup_logs_status ON pickup_drop_logs (status);

CREATE TRIGGER trg_pickup_drop_logs_updated_at
BEFORE UPDATE ON pickup_drop_logs
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 6. tracking_events
-- ============================================================

CREATE TABLE tracking_events (
  id              BIGSERIAL PRIMARY KEY,
  pickup_log_id   UUID NOT NULL REFERENCES pickup_drop_logs(id) ON DELETE CASCADE,
  actor_user_id   UUID REFERENCES users(id) ON DELETE SET NULL,
  event_type      tracking_event_type NOT NULL,
  latitude        DOUBLE PRECISION,
  longitude       DOUBLE PRECISION,
  heading         DOUBLE PRECISION,
  speed_kmh       DOUBLE PRECISION,
  notes           TEXT,
  recorded_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_tracking_events_log_time
  ON tracking_events (pickup_log_id, recorded_at DESC);

-- ============================================================
-- 7. safety_checklists
-- ============================================================

CREATE TABLE safety_checklists (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pickup_log_id   UUID NOT NULL REFERENCES pickup_drop_logs(id) ON DELETE CASCADE,
  completed_by_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  item_key        VARCHAR(80) NOT NULL,
  item_label      VARCHAR(200) NOT NULL,
  is_checked      BOOLEAN NOT NULL DEFAULT FALSE,
  checked_at      TIMESTAMPTZ,
  notes           TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (pickup_log_id, item_key)
);

CREATE INDEX idx_safety_checklists_log ON safety_checklists (pickup_log_id);

CREATE TRIGGER trg_safety_checklists_updated_at
BEFORE UPDATE ON safety_checklists
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 8. completed_trainings
-- ============================================================

CREATE TABLE completed_trainings (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  training_code     VARCHAR(80) NOT NULL,
  training_title    VARCHAR(200) NOT NULL,
  score_percent     INT CHECK (score_percent BETWEEN 0 AND 100),
  certificate_url   TEXT,
  completed_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at        TIMESTAMPTZ,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, training_code)
);

CREATE INDEX idx_completed_trainings_user ON completed_trainings (user_id);

CREATE TRIGGER trg_completed_trainings_updated_at
BEFORE UPDATE ON completed_trainings
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- 9. notification_history
-- ============================================================

CREATE TABLE notification_history (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  recipient_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  pickup_log_id   UUID REFERENCES pickup_drop_logs(id) ON DELETE SET NULL,
  channel         notification_channel NOT NULL,
  title           VARCHAR(200) NOT NULL,
  body            TEXT NOT NULL,
  status          notification_status NOT NULL DEFAULT 'PENDING',
  error_message   TEXT,
  sent_at         TIMESTAMPTZ,
  read_at         TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_recipient ON notification_history (recipient_id, created_at DESC);
CREATE INDEX idx_notifications_log ON notification_history (pickup_log_id);
CREATE INDEX idx_notifications_status ON notification_history (status);

CREATE TRIGGER trg_notification_history_updated_at
BEFORE UPDATE ON notification_history
FOR EACH ROW EXECUTE FUNCTION set_updated_at();
