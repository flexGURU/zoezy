-- =========================
-- ENUM TYPES
-- =========================
DROP TYPE IF EXISTS user_status CASCADE;
DROP TYPE IF EXISTS lead_source_type CASCADE;
DROP TYPE IF EXISTS subscription_status CASCADE;
DROP TYPE IF EXISTS invoice_status CASCADE;
DROP TYPE IF EXISTS role_type CASCADE;

CREATE TYPE user_status AS ENUM ('active', 'inactive', 'suspended', 'prospect');

CREATE TYPE lead_source_type AS ENUM (
    'instagram', 'facebook', 'tiktok', 'youtube',
    'referral', 'walk_in', 'website', 'other'
);

CREATE TYPE subscription_status AS ENUM ('active', 'paused', 'cancelled', 'expired');

CREATE TYPE invoice_status AS ENUM ('draft', 'sent', 'paid', 'overdue', 'void');

CREATE TYPE role_type AS ENUM ('admin', 'client');
-- =========================
-- USER
-- =========================

DROP TABLE IF EXISTS "user" CASCADE;

CREATE TABLE "user" (
    id              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    full_name       VARCHAR(201) GENERATED ALWAYS AS (first_name || ' ' || last_name) STORED,
    email           TEXT NOT NULL UNIQUE,
    phone           VARCHAR(30) NOT NULL,
    status          user_status NOT NULL DEFAULT 'active',
    hashed_password   TEXT NOT NULL,
    role_type        role_type NOT NULL DEFAULT 'client',
    avatar_url      VARCHAR(500),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_user_email  ON "user"(email);
CREATE INDEX idx_user_status ON "user"(status);


-- =========================
-- CLIENT
-- =========================

DROP TABLE IF EXISTS client CASCADE;

CREATE TABLE client (
    id              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id         INT NOT NULL UNIQUE REFERENCES "user"(id) ON DELETE RESTRICT,
    full_name       VARCHAR(201) NOT NULL,
    lead_source     lead_source_type,
    gender          VARCHAR(20),
    goals           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_client_user ON client(user_id);


-- =========================
-- SUBSCRIPTION TYPE
-- =========================

DROP TABLE IF EXISTS subscription_type CASCADE;

CREATE TABLE subscription_type (
    id                  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name                VARCHAR(150) NOT NULL UNIQUE,
    description         TEXT,
    monthly_unit_price  NUMERIC(12,2) NOT NULL CHECK (monthly_unit_price >= 0),
    sessions_per_month  INT,
    is_active           BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =========================
-- SUBSCRIPTION
-- =========================

DROP TABLE IF EXISTS subscription CASCADE;

CREATE TABLE subscription (
    id                  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id           INT NOT NULL REFERENCES client(id) ON DELETE RESTRICT,
    subscription_type_id INT NOT NULL REFERENCES subscription_type(id) ON DELETE RESTRICT,
    from_date           DATE NOT NULL,
    to_date             DATE GENERATED ALWAYS AS ((from_date + INTERVAL '30 days')::date) STORED,
    status              subscription_status NOT NULL DEFAULT 'active',
    price_at_booking    NUMERIC(12,2) NOT NULL,
    auto_renew          BOOLEAN NOT NULL DEFAULT FALSE,
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_subscription_dates CHECK (to_date > from_date)
);

CREATE INDEX idx_subscription_client ON subscription(client_id);
CREATE INDEX idx_subscription_dates  ON subscription(from_date, to_date);
CREATE INDEX idx_subscription_status ON subscription(status);


-- =========================
-- INVOICE
-- =========================

DROP TABLE IF EXISTS invoice CASCADE;

CREATE TABLE invoice (
    id                  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_number      VARCHAR(50) NOT NULL UNIQUE,
    posting_date        DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date            DATE,
    client_id           INT NOT NULL REFERENCES client(id) ON DELETE RESTRICT,
    subscription_id     INT REFERENCES subscription(id) ON DELETE SET NULL,
    subscription_type_id INT NOT NULL REFERENCES subscription_type(id) ON DELETE RESTRICT,
    price               NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    tax_rate            NUMERIC(5,4) DEFAULT 0,
    total_amount        NUMERIC(12,2) GENERATED ALWAYS AS (price + (price * tax_rate)) STORED,
    status              invoice_status NOT NULL DEFAULT 'draft',
    payment_method      TEXT,
    paid_at             TIMESTAMPTZ,
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_invoice_paid CHECK (
        (status = 'paid' AND paid_at IS NOT NULL) OR status <> 'paid'
    )
);

CREATE INDEX idx_invoice_client  ON invoice(client_id);
CREATE INDEX idx_invoice_posting ON invoice(posting_date);
CREATE INDEX idx_invoice_status  ON invoice(status);


-- Invoice number sequence + trigger
DROP SEQUENCE IF EXISTS invoice_number_seq CASCADE;
DROP FUNCTION IF EXISTS generate_invoice_number() CASCADE;

CREATE SEQUENCE invoice_number_seq START 1;

CREATE OR REPLACE FUNCTION generate_invoice_number()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.invoice_number IS NULL OR NEW.invoice_number = '' THEN
        NEW.invoice_number := 'INV-' || TO_CHAR(NOW(), 'YYYY') || '-' ||
                              LPAD(nextval('invoice_number_seq')::TEXT, 5, '0');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_invoice_number
BEFORE INSERT ON invoice
FOR EACH ROW EXECUTE FUNCTION generate_invoice_number();


-- =========================
-- EXERCISE TYPE
-- =========================

DROP TABLE IF EXISTS exercise_type CASCADE;

CREATE TABLE exercise_type (
    id              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(150) NOT NULL UNIQUE,
    body_part       TEXT NOT NULL,
    description     TEXT,
    instructions    TEXT,
    difficulty      TEXT,
    equipment       VARCHAR(200),
    video_url       VARCHAR(500),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =========================
-- EXERCISE LOG
-- =========================

DROP TABLE IF EXISTS exercise_log CASCADE;

CREATE TABLE exercise_log (
    id              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id       INT NOT NULL REFERENCES client(id) ON DELETE CASCADE,
    log_date        DATE NOT NULL DEFAULT CURRENT_DATE,
    day_of_week     TEXT GENERATED ALWAYS AS (
        CASE EXTRACT(DOW FROM log_date)
            WHEN 0 THEN 'sunday'
            WHEN 1 THEN 'monday'
            WHEN 2 THEN 'tuesday'
            WHEN 3 THEN 'wednesday'
            WHEN 4 THEN 'thursday'
            WHEN 5 THEN 'friday'
            WHEN 6 THEN 'saturday'
        END
    ) STORED,
    body_part_focus TEXT,
    session_notes   TEXT,
    duration_minutes INT,
    trainer_notes   TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_exercise_log_client ON exercise_log(client_id);
CREATE INDEX idx_exercise_log_date   ON exercise_log(log_date);


-- =========================
-- EXERCISE LOG LINE
-- =========================

DROP TABLE IF EXISTS exercise_log_line CASCADE;

CREATE TABLE exercise_log_line (
    id                  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    exercise_log_id     INT NOT NULL REFERENCES exercise_log(id) ON DELETE CASCADE,
    exercise_type_id    INT NOT NULL REFERENCES exercise_type(id) ON DELETE RESTRICT,
    set_number          SMALLINT NOT NULL DEFAULT 1 CHECK (set_number > 0),
    reps                SMALLINT CHECK (reps > 0),
    weight_kg           NUMERIC(6,2) CHECK (weight_kg >= 0),
    duration_seconds    INT CHECK (duration_seconds > 0),
    distance_meters     NUMERIC(8,2) CHECK (distance_meters > 0),
    rest_seconds        INT CHECK (rest_seconds >= 0),
    rpe                 SMALLINT CHECK (rpe BETWEEN 1 AND 10),
    notes               TEXT,
    sort_order          SMALLINT NOT NULL DEFAULT 0,

    CONSTRAINT chk_exercise_has_measure CHECK (
        reps IS NOT NULL OR duration_seconds IS NOT NULL OR distance_meters IS NOT NULL
    )
);

CREATE INDEX idx_log_line_log      ON exercise_log_line(exercise_log_id);
CREATE INDEX idx_log_line_exercise ON exercise_log_line(exercise_type_id);


-- =========================
-- UPDATED_AT TRIGGER
-- =========================

DROP FUNCTION IF EXISTS set_updated_at() CASCADE;

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        '"user"', 'client', 'subscription_type',
        'subscription', 'invoice', 'exercise_type', 'exercise_log'
    ]
    LOOP
        EXECUTE format(
            'CREATE TRIGGER trg_%s_updated_at
             BEFORE UPDATE ON %s
             FOR EACH ROW EXECUTE FUNCTION set_updated_at();',
            regexp_replace(t, '[^a-z]', '', 'g'), t
        );
    END LOOP;
END;
$$;


-- =========================
-- CLIENT NAME SYNC
-- =========================

DROP FUNCTION IF EXISTS sync_client_full_name() CASCADE;

CREATE OR REPLACE FUNCTION sync_client_full_name()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE client
    SET full_name = NEW.first_name || ' ' || NEW.last_name
    WHERE user_id = NEW.id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_user_fullname_sync
AFTER UPDATE OF first_name, last_name ON "user"
FOR EACH ROW EXECUTE FUNCTION sync_client_full_name();