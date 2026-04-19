-- =========================================================
-- File: etl_gap2_load.sql
-- Purpose: Load raw CSV files into staging tables
-- Run Method: psql
-- Rerunnable: Yes
-- Strategy: TRUNCATE + reload
-- =========================================================

CREATE SCHEMA IF NOT EXISTS staging;

-- =========================================================
-- STAGING TABLES
-- =========================================================

CREATE TABLE IF NOT EXISTS staging.machines_stg (
    machine_id TEXT,
    tool_type TEXT,
    status TEXT,
    location TEXT,
    install_date TEXT,
    batch_id TEXT,
    load_ts TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.operators_stg (
    operator_id TEXT,
    first_name TEXT,
    last_name TEXT,
    shift TEXT,
    certification_level TEXT,
    batch_id TEXT,
    load_ts TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.lots_stg (
    lot_id TEXT,
    product_type TEXT,
    start_time TEXT,
    end_time TEXT,
    operator_id TEXT,
    machine_id TEXT,
    status TEXT,
    batch_id TEXT,
    load_ts TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.throughput_stg (
    log_id TEXT,
    lot_id TEXT,
    machine_id TEXT,
    step_name TEXT,
    duration_seconds TEXT,
    result TEXT,
    start_ts TEXT,
    end_ts TEXT,
    batch_id TEXT,
    load_ts TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.downtime_events_stg (
    event_id TEXT,
    date TEXT,
    machine_id TEXT,
    reason_code TEXT,
    downtime_seconds TEXT,
    batch_id TEXT,
    load_ts TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.tool_time_stg (
    date TEXT,
    machine_id TEXT,
    available_seconds TEXT,
    downtime_seconds TEXT,
    batch_id TEXT,
    load_ts TIMESTAMP
);

-- =========================================================
-- TRUNCATE STAGING TABLES (RERUNNABLE LOAD)
-- =========================================================

TRUNCATE staging.machines_stg;
TRUNCATE staging.operators_stg;
TRUNCATE staging.lots_stg;
TRUNCATE staging.throughput_stg;
TRUNCATE staging.downtime_events_stg;
TRUNCATE staging.tool_time_stg;

-- =========================================================
-- LOAD RAW CSV FILES INTO STAGING
-- =========================================================

\copy staging.machines_stg(machine_id, tool_type, status, location, install_date) FROM '01_Data/01_Raw_Data/machines.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '');

\copy staging.operators_stg(operator_id, first_name, last_name, shift, certification_level) FROM '01_Data/01_Raw_Data/operators.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '');

\copy staging.lots_stg(lot_id, product_type, start_time, end_time, operator_id, machine_id, status) FROM '01_Data/01_Raw_Data/lots.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '');

\copy staging.throughput_stg(log_id, lot_id, machine_id, step_name, duration_seconds, result, start_ts, end_ts) FROM '01_Data/01_Raw_Data/throughput_v2.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '');

\copy staging.downtime_events_stg(event_id, date, machine_id, reason_code, downtime_seconds) FROM '01_Data/01_Raw_Data/downtime_events.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '');

\copy staging.tool_time_stg(date, machine_id, available_seconds, downtime_seconds) FROM '01_Data/01_Raw_Data/tool_time.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '');

-- =========================================================
-- LOAD METADATA
-- =========================================================

UPDATE staging.machines_stg
SET batch_id = 'batch_001',
    load_ts = CURRENT_TIMESTAMP
WHERE batch_id IS NULL;

UPDATE staging.operators_stg
SET batch_id = 'batch_001',
    load_ts = CURRENT_TIMESTAMP
WHERE batch_id IS NULL;

UPDATE staging.lots_stg
SET batch_id = 'batch_001',
    load_ts = CURRENT_TIMESTAMP
WHERE batch_id IS NULL;

UPDATE staging.throughput_stg
SET batch_id = 'batch_001',
    load_ts = CURRENT_TIMESTAMP
WHERE batch_id IS NULL;

UPDATE staging.downtime_events_stg
SET batch_id = 'batch_001',
    load_ts = CURRENT_TIMESTAMP
WHERE batch_id IS NULL;

UPDATE staging.tool_time_stg
SET batch_id = 'batch_001',
    load_ts = CURRENT_TIMESTAMP
WHERE batch_id IS NULL;