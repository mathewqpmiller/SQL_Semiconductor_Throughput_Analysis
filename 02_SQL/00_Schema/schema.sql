/*
  Project: SQL Semiconductor Throughput Analysis
  File:    schema.sql
  Dialect: PostgreSQL (recommended)

  Notes:
  - This schema models a simplified fab environment for throughput, downtime, WIP/lot flow, and KPI diagnostics.
  - Keep "code defines truth": update this file if the schema changes, then reflect in docs (Data Dictionary).
*/

-- Optional: isolate objects in a dedicated schema
-- CREATE SCHEMA IF NOT EXISTS fab;
-- SET search_path TO fab;

-- =========================
-- 1) DIMENSION TABLES
-- =========================

CREATE TABLE IF NOT EXISTS tools (
  tool_id         BIGSERIAL PRIMARY KEY,
  tool_name       TEXT NOT NULL UNIQUE,
  tool_type       TEXT NOT NULL,
  tool_group      TEXT,
  area            TEXT,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS fault_codes (
  fault_code      TEXT PRIMARY KEY,
  fault_category  TEXT NOT NULL,
  fault_desc      TEXT,
  severity        SMALLINT,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_fault_severity
    CHECK (severity IS NULL OR (severity >= 1 AND severity <= 5))
);

CREATE TABLE IF NOT EXISTS recipes (
  recipe_id       BIGSERIAL PRIMARY KEY,
  recipe_name     TEXT NOT NULL UNIQUE,
  process_step    TEXT NOT NULL,              -- e.g., DIFFUSION, IMPLANT, METAL, etc.
  complexity_tier SMALLINT,                    -- optional (1=low, 3=high)
  nominal_lph     NUMERIC(10,2),               -- optional baseline
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_recipe_complexity
    CHECK (complexity_tier IS NULL OR (complexity_tier >= 1 AND complexity_tier <= 3))
);

CREATE TABLE IF NOT EXISTS operators (
  operator_id     BIGSERIAL PRIMARY KEY,
  operator_name   TEXT NOT NULL,
  team            TEXT,
  role            TEXT,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS shifts (
  shift_id        SMALLSERIAL PRIMARY KEY,
  shift_name      TEXT NOT NULL UNIQUE,        -- e.g., "Day", "Night"
  start_time      TIME NOT NULL,               -- local time
  end_time        TIME NOT NULL,               -- local time
  shift_length_hr SMALLINT NOT NULL DEFAULT 12,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_shift_length
    CHECK (shift_length_hr > 0 AND shift_length_hr <= 16)
);

-- =========================
-- 2) FACT / EVENT TABLES
-- =========================

-- Tool state events (RUN/IDLE/DOWN) across time
CREATE TABLE IF NOT EXISTS tool_events (
  tool_event_id     BIGSERIAL PRIMARY KEY,
  tool_id           BIGINT NOT NULL REFERENCES tools(tool_id),
  event_start_ts    TIMESTAMPTZ NOT NULL,
  event_end_ts      TIMESTAMPTZ NOT NULL,
  tool_state        TEXT NOT NULL,                  -- RUN / IDLE / DOWN
  recipe_id         BIGINT REFERENCES recipes(recipe_id),
  operator_id       BIGINT REFERENCES operators(operator_id),
  shift_id          SMALLINT REFERENCES shifts(shift_id),
  notes             TEXT,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_tool_state
    CHECK (tool_state IN ('RUN','IDLE','DOWN')),
  CONSTRAINT chk_tool_event_time
    CHECK (event_end_ts > event_start_ts)
);

-- Raw throughput events (source-of-truth loaded from throughput.csv)
CREATE TABLE IF NOT EXISTS throughput (
  throughput_event_id  BIGSERIAL PRIMARY KEY,
  tool_id              BIGINT NOT NULL REFERENCES tools(tool_id),
  recipe_id            BIGINT REFERENCES recipes(recipe_id),
  lot_id               TEXT,

  start_ts             TIMESTAMPTZ NOT NULL,
  end_ts               TIMESTAMPTZ NOT NULL,

  wafers_processed     INTEGER,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT chk_throughput_ts_order
    CHECK (end_ts >= start_ts)
);

-- Throughput by tool (can be hourly or per-shift; supports your KPI tables)
CREATE TABLE IF NOT EXISTS tool_throughput (
  throughput_id      BIGSERIAL PRIMARY KEY,
  tool_id            BIGINT NOT NULL REFERENCES tools(tool_id),
  recipe_id          BIGINT REFERENCES recipes(recipe_id),
  shift_id           SMALLINT REFERENCES shifts(shift_id),

  -- Grain controls (choose one: hour_start_ts OR shift_date)
  hour_start_ts      TIMESTAMPTZ,                  -- preferred for time-of-day patterns
  shift_date         DATE,                         -- optional rollup anchor

  lots_processed     INTEGER NOT NULL DEFAULT 0,
  wafers_processed   INTEGER NOT NULL DEFAULT 0,

  run_time_min       NUMERIC(12,2) DEFAULT 0,
  idle_time_min      NUMERIC(12,2) DEFAULT 0,
  down_time_min      NUMERIC(12,2) DEFAULT 0,

  lph                NUMERIC(12,4),                -- lots per hour (computed upstream or via view)
  created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT chk_counts_nonneg
    CHECK (lots_processed >= 0 AND wafers_processed >= 0),
  CONSTRAINT chk_times_nonneg
    CHECK (
      run_time_min IS NULL OR run_time_min >= 0
    )
);

-- Downtime events with fault attribution (subset of DOWN or more granular)
CREATE TABLE IF NOT EXISTS downtime_events (
  downtime_event_id  BIGSERIAL PRIMARY KEY,
  tool_id            BIGINT NOT NULL REFERENCES tools(tool_id),
  fault_code         TEXT REFERENCES fault_codes(fault_code),
  downtime_start_ts  TIMESTAMPTZ NOT NULL,
  downtime_end_ts    TIMESTAMPTZ NOT NULL,
  operator_id        BIGINT REFERENCES operators(operator_id),
  shift_id           SMALLINT REFERENCES shifts(shift_id),
  is_planned         BOOLEAN NOT NULL DEFAULT FALSE,
  comments           TEXT,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_downtime_time
    CHECK (downtime_end_ts > downtime_start_ts)
);

-- Lot movement history to support cycle time / WIP stacking logic
CREATE TABLE IF NOT EXISTS lot_history (
  lot_event_id       BIGSERIAL PRIMARY KEY,
  lot_id             TEXT NOT NULL,
  tool_id            BIGINT REFERENCES tools(tool_id),
  recipe_id          BIGINT REFERENCES recipes(recipe_id),
  process_step       TEXT,
  move_in_ts         TIMESTAMPTZ NOT NULL,
  move_out_ts        TIMESTAMPTZ NOT NULL,
  wafers_in_lot      INTEGER,
  shift_id           SMALLINT REFERENCES shifts(shift_id),
  created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_lot_time
    CHECK (move_out_ts > move_in_ts),
  CONSTRAINT chk_wafers_nonneg
    CHECK (wafers_in_lot IS NULL OR wafers_in_lot >= 0)
);

-- =========================
-- 3) INDEXES (performance)
-- =========================

CREATE INDEX IF NOT EXISTS idx_tool_events_tool_time
  ON tool_events (tool_id, event_start_ts);

CREATE INDEX IF NOT EXISTS idx_tool_events_state_time
  ON tool_events (tool_state, event_start_ts);

CREATE INDEX IF NOT EXISTS idx_tool_throughput_tool_time
  ON tool_throughput (tool_id, hour_start_ts);

CREATE INDEX IF NOT EXISTS idx_downtime_tool_time
  ON downtime_events (tool_id, downtime_start_ts);

CREATE INDEX IF NOT EXISTS idx_downtime_fault
  ON downtime_events (fault_code);

CREATE INDEX IF NOT EXISTS idx_lot_history_lot_time
  ON lot_history (lot_id, move_in_ts);

CREATE INDEX IF NOT EXISTS idx_lot_history_tool_time
  ON lot_history (tool_id, move_in_ts);
