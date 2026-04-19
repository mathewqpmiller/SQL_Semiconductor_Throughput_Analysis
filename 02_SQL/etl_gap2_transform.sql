-- =========================================================
-- File: etl_gap2_transform.sql
-- Purpose: Transform validated staging data into fab dimension and fact tables
-- Run Method: psql
-- Rerunnable: Yes
-- Strategy: Deterministic inserts/upserts, avoid duplicate fact loads
-- Target Schema: fab
-- =========================================================

-- Step 1: Ensure target schema exists
CREATE SCHEMA IF NOT EXISTS fab;

-- Step 2: Load dimension tables
-- Example:
-- INSERT INTO fab.tools (tool_id, tool_name, tool_type)
-- SELECT DISTINCT
--     tool_id,
--     tool_name,
--     tool_type
-- FROM staging.tools_stg
-- WHERE tool_id IS NOT NULL
-- ON CONFLICT (tool_id) DO NOTHING;

-- Step 3: Load fact tables
-- Example:
-- INSERT INTO fab.tool_throughput (tool_id, event_hour, throughput_qty)
-- SELECT
--     tool_id,
--     event_hour,
--     throughput_qty
-- FROM staging.tool_throughput_stg;

-- Step 4: Prevent duplicate fact loads
-- This may later use:
-- - natural key anti-joins
-- - ON CONFLICT
-- - MERGE logic
-- - batch_id filters

-- End of transform script