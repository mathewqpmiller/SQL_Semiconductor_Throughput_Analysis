-- =========================================================
-- File: gap_validations.sql
-- Purpose: Run ETL GAP2 data quality validations
-- Scope: Structural, Referential Integrity, Business Rules, Reconciliation
-- =========================================================

SET search_path TO staging, public;

-- ============================================
-- STEP_01_STRUCTURAL_ROW_COUNTS
-- ============================================

SELECT 'machines_stg' AS table_name, COUNT(*) AS row_count,
       CASE WHEN COUNT(*) > 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.machines_stg

UNION ALL
SELECT 'operators_stg', COUNT(*),
       CASE WHEN COUNT(*) > 0 THEN 'PASS' ELSE 'FAIL' END
FROM staging.operators_stg

UNION ALL
SELECT 'lots_stg', COUNT(*),
       CASE WHEN COUNT(*) > 0 THEN 'PASS' ELSE 'FAIL' END
FROM staging.lots_stg

UNION ALL
SELECT 'throughput_stg', COUNT(*),
       CASE WHEN COUNT(*) > 0 THEN 'PASS' ELSE 'FAIL' END
FROM staging.throughput_stg

UNION ALL
SELECT 'downtime_events_stg', COUNT(*),
       CASE WHEN COUNT(*) > 0 THEN 'PASS' ELSE 'FAIL' END
FROM staging.downtime_events_stg

UNION ALL
SELECT 'tool_time_stg', COUNT(*),
       CASE WHEN COUNT(*) > 0 THEN 'PASS' ELSE 'FAIL' END
FROM staging.tool_time_stg;

-- ============================================
-- STEP_02_STRUCTURAL_KEY_NULLS
-- Goal: key / natural key columns should not be null
-- ============================================

SELECT
    'machines_stg.machine_id' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.machines_stg
WHERE machine_id IS NULL

UNION ALL

SELECT
    'operators_stg.operator_id' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.operators_stg
WHERE operator_id IS NULL

UNION ALL

SELECT
    'lots_stg.lot_id' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.lots_stg
WHERE lot_id IS NULL

UNION ALL

SELECT
    'throughput_stg.log_id' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg
WHERE log_id IS NULL

UNION ALL

SELECT
    'downtime_events_stg.event_id' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.downtime_events_stg
WHERE event_id IS NULL

UNION ALL

SELECT
    'tool_time_stg.machine_id' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg
WHERE machine_id IS NULL

UNION ALL

SELECT
    'tool_time_stg.date' AS check_name,
    COUNT(*) AS null_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg
WHERE date IS NULL;

-- ============================================
-- STEP_03_STRUCTURAL_REQUIRED_COLUMNS
-- Goal: required business columns meet completeness thresholds
-- Threshold: 99.00%
-- ============================================

SELECT
    'machines_stg.machine_id completeness' AS check_name,
    COUNT(*) AS total_rows,
    COUNT(machine_id) AS populated_rows,
    ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2) AS pct_populated,
    CASE
        WHEN ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM staging.machines_stg

UNION ALL

SELECT
    'machines_stg.tool_type completeness',
    COUNT(*),
    COUNT(tool_type),
    ROUND(100.0 * COUNT(tool_type) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(tool_type) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.machines_stg

UNION ALL

SELECT
    'machines_stg.status completeness',
    COUNT(*),
    COUNT(status),
    ROUND(100.0 * COUNT(status) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(status) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.machines_stg

UNION ALL

SELECT
    'operators_stg.operator_id completeness',
    COUNT(*),
    COUNT(operator_id),
    ROUND(100.0 * COUNT(operator_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(operator_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.operators_stg

UNION ALL

SELECT
    'operators_stg.shift completeness',
    COUNT(*),
    COUNT(shift),
    ROUND(100.0 * COUNT(shift) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(shift) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.operators_stg

UNION ALL

SELECT
    'lots_stg.lot_id completeness',
    COUNT(*),
    COUNT(lot_id),
    ROUND(100.0 * COUNT(lot_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(lot_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.lots_stg

UNION ALL

SELECT
    'lots_stg.start_time completeness',
    COUNT(*),
    COUNT(start_time),
    ROUND(100.0 * COUNT(start_time) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(start_time) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.lots_stg

UNION ALL

SELECT
    'lots_stg.machine_id completeness',
    COUNT(*),
    COUNT(machine_id),
    ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.lots_stg

UNION ALL

SELECT
    'throughput_stg.log_id completeness',
    COUNT(*),
    COUNT(log_id),
    ROUND(100.0 * COUNT(log_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(log_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.throughput_stg

UNION ALL

SELECT
    'throughput_stg.lot_id completeness',
    COUNT(*),
    COUNT(lot_id),
    ROUND(100.0 * COUNT(lot_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(lot_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.throughput_stg

UNION ALL

SELECT
    'throughput_stg.machine_id completeness',
    COUNT(*),
    COUNT(machine_id),
    ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.throughput_stg

UNION ALL

SELECT
    'throughput_stg.start_ts completeness',
    COUNT(*),
    COUNT(start_ts),
    ROUND(100.0 * COUNT(start_ts) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(start_ts) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.throughput_stg

UNION ALL

SELECT
    'throughput_stg.end_ts completeness',
    COUNT(*),
    COUNT(end_ts),
    ROUND(100.0 * COUNT(end_ts) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(end_ts) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.throughput_stg

UNION ALL

SELECT
    'downtime_events_stg.event_id completeness',
    COUNT(*),
    COUNT(event_id),
    ROUND(100.0 * COUNT(event_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(event_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.downtime_events_stg

UNION ALL

SELECT
    'downtime_events_stg.machine_id completeness',
    COUNT(*),
    COUNT(machine_id),
    ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.downtime_events_stg

UNION ALL

SELECT
    'downtime_events_stg.reason_code completeness',
    COUNT(*),
    COUNT(reason_code),
    ROUND(100.0 * COUNT(reason_code) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(reason_code) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.downtime_events_stg

UNION ALL

SELECT
    'tool_time_stg.date completeness',
    COUNT(*),
    COUNT(date),
    ROUND(100.0 * COUNT(date) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(date) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.tool_time_stg

UNION ALL

SELECT
    'tool_time_stg.machine_id completeness',
    COUNT(*),
    COUNT(machine_id),
    ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(machine_id) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.tool_time_stg

UNION ALL

SELECT
    'tool_time_stg.available_seconds completeness',
    COUNT(*),
    COUNT(available_seconds),
    ROUND(100.0 * COUNT(available_seconds) / NULLIF(COUNT(*), 0), 2),
    CASE
        WHEN ROUND(100.0 * COUNT(available_seconds) / NULLIF(COUNT(*), 0), 2) >= 99.00 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM staging.tool_time_stg;

-- ============================================
-- STEP_04_STRUCTURAL_CAST_CHECKS
-- Goal: staging values can safely cast to expected target types
-- ============================================

SELECT
  'lots_stg.start_time format check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.lots_stg
WHERE start_time IS NOT NULL
  AND start_time !~ '^\d{4}-\d{2}-\d{2}';

SELECT
  'throughput_stg.start_ts format check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg
WHERE start_ts IS NOT NULL
  AND start_ts !~ '^\d{4}-\d{2}-\d{2}';

SELECT
  'throughput_stg.end_ts format check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg
WHERE end_ts IS NOT NULL
  AND end_ts !~ '^\d{4}-\d{2}-\d{2}';

SELECT
  'tool_time_stg.date format check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg
WHERE date IS NOT NULL
  AND date !~ '^\d{4}-\d{2}-\d{2}$';

SELECT
  'tool_time_stg.available_seconds numeric check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg
WHERE available_seconds IS NOT NULL
  AND NOT (available_seconds ~ '^\d+(\.\d+)?$');

SELECT
  'throughput_stg.duration_seconds numeric check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg
WHERE duration_seconds IS NOT NULL
  AND NOT (duration_seconds ~ '^\d+(\.\d+)?$');

-- ============================================
-- STEP_05_REFERENTIAL_INTEGRITY_VALIDATIONS
-- Goal: all foreign keys map to valid dimension records
-- ============================================

SELECT
  'throughput_stg.machine_id → machines_stg' AS check_name,
  COUNT(*) AS orphan_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg t
LEFT JOIN staging.machines_stg m
  ON t.machine_id = m.machine_id
WHERE t.machine_id IS NOT NULL
  AND m.machine_id IS NULL;

SELECT
  'throughput_stg.lot_id → lots_stg' AS check_name,
  COUNT(*) AS orphan_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg t
LEFT JOIN staging.lots_stg l
  ON t.lot_id = l.lot_id
WHERE t.lot_id IS NOT NULL
  AND l.lot_id IS NULL;

SELECT
  'lots_stg.machine_id → machines_stg' AS check_name,
  COUNT(*) AS orphan_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.lots_stg l
LEFT JOIN staging.machines_stg m
  ON l.machine_id = m.machine_id
WHERE l.machine_id IS NOT NULL
  AND m.machine_id IS NULL;

SELECT
  'lots_stg.operator_id → operators_stg' AS check_name,
  COUNT(*) AS orphan_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.lots_stg l
LEFT JOIN staging.operators_stg o
  ON l.operator_id = o.operator_id
WHERE l.operator_id IS NOT NULL
  AND o.operator_id IS NULL;

SELECT
  'downtime_events_stg.machine_id → machines_stg' AS check_name,
  COUNT(*) AS orphan_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.downtime_events_stg d
LEFT JOIN staging.machines_stg m
  ON d.machine_id = m.machine_id
WHERE d.machine_id IS NOT NULL
  AND m.machine_id IS NULL;

SELECT
  'tool_time_stg.machine_id → machines_stg' AS check_name,
  COUNT(*) AS orphan_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg t
LEFT JOIN staging.machines_stg m
  ON t.machine_id = m.machine_id
WHERE t.machine_id IS NOT NULL
  AND m.machine_id IS NULL;

-- ============================================
-- STEP_06_BUSINESS_RULE_VALIDATIONS
-- Goal: values follow expected operational logic
-- ============================================

-- Rule 1 — no negative durations in core throughput
SELECT
  'throughput negative duration check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM throughput
WHERE end_ts < start_ts;

-- Rule 2 — start and end timestamps should both exist together in staging
SELECT
  'throughput_stg partial timestamp pair check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg
WHERE (start_ts IS NULL AND end_ts IS NOT NULL)
   OR (start_ts IS NOT NULL AND end_ts IS NULL);

-- Rule 3 — allowed lot statuses
SELECT
  'lots_stg status domain check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.lots_stg
WHERE status IS NOT NULL
  AND TRIM(status) NOT IN ('Aborted', 'Completed', 'Running');

-- Rule 4 — allowed operator shifts
SELECT
  'operators_stg shift domain check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.operators_stg
WHERE shift IS NOT NULL
  AND TRIM(shift) NOT IN ('A', 'B', 'C');

-- Rule 5 — non-negative available seconds
SELECT
  'tool_time_stg available_seconds nonnegative check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg
WHERE available_seconds IS NOT NULL
  AND available_seconds ~ '^\d+(\.\d+)?$'
  AND available_seconds::numeric < 0;

-- Rule 6 — non-negative downtime seconds
SELECT
  'tool_time_stg downtime_seconds nonnegative check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.tool_time_stg
WHERE downtime_seconds IS NOT NULL
  AND downtime_seconds ~ '^\d+(\.\d+)?$'
  AND downtime_seconds::numeric < 0;

-- Rule 7 — non-negative throughput duration
SELECT
  'throughput_stg duration_seconds nonnegative check' AS check_name,
  COUNT(*) AS invalid_count,
  CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM staging.throughput_stg
WHERE duration_seconds IS NOT NULL
  AND duration_seconds ~ '^\d+(\.\d+)?$'
  AND duration_seconds::numeric < 0;

-- ============================================
-- STEP_07_RECONCILIATION_CHECKS
-- Goal: compare staging and core counts / totals where applicable
-- Note: reconciliation checks compare staging to core.
-- Current FAIL results are expected until the core throughput table is populated.
-- ============================================

-- 1. Throughput row count reconciliation
SELECT
  'throughput row count reconciliation' AS check_name,
  (SELECT COUNT(*) FROM staging.throughput_stg) AS staging_count,
  (SELECT COUNT(*) FROM throughput) AS core_count,
  CASE
    WHEN (SELECT COUNT(*) FROM staging.throughput_stg) = (SELECT COUNT(*) FROM throughput)
    THEN 'PASS'
    ELSE 'FAIL'
  END AS status;

-- 2. Throughput lot_id distinct count reconciliation
SELECT
  'throughput distinct lot_id reconciliation' AS check_name,
  (SELECT COUNT(DISTINCT lot_id) FROM staging.throughput_stg) AS staging_distinct_lot_id_count,
  (SELECT COUNT(DISTINCT lot_id) FROM throughput) AS core_distinct_lot_id_count,
  CASE
    WHEN (SELECT COUNT(DISTINCT lot_id) FROM staging.throughput_stg)
       = (SELECT COUNT(DISTINCT lot_id) FROM throughput)
    THEN 'PASS'
    ELSE 'FAIL'
  END AS status;

-- -- 3. Throughput machine_id distinct count reconciliation
-- SELECT
--   'throughput distinct machine_id reconciliation' AS check_name,
--   (SELECT COUNT(DISTINCT machine_id) FROM staging.throughput_stg) AS staging_distinct_machine_id_count,
--   (SELECT COUNT(DISTINCT machine_id) FROM throughput) AS core_distinct_machine_id_count,
--   CASE
--     WHEN (SELECT COUNT(DISTINCT machine_id) FROM staging.throughput_stg)
--        = (SELECT COUNT(DISTINCT machine_id) FROM throughput)
--     THEN 'PASS'
--     ELSE 'FAIL'
--   END AS status;

-- --4. Throughput duration total reconciliation
-- SELECT
--   'throughput duration_seconds total reconciliation' AS check_name,
--   (
--     SELECT COALESCE(SUM(duration_seconds::numeric), 0)
--     FROM staging.throughput_stg
--     WHERE duration_seconds ~ '^\d+(\.\d+)?$'
--   ) AS staging_duration_total,
--   (
--     SELECT COALESCE(SUM(duration_seconds), 0)
--     FROM throughput
--   ) AS core_duration_total,
--   CASE
--     WHEN (
--       SELECT COALESCE(SUM(duration_seconds::numeric), 0)
--       FROM staging.throughput_stg
--       WHERE duration_seconds ~ '^\d+(\.\d+)?$'
--     ) = (
--       SELECT COALESCE(SUM(duration_seconds), 0)
--       FROM throughput
--     )
--     THEN 'PASS'
--     ELSE 'FAIL'
--   END AS status;

-- ---------------------------------------------------------
-- RECONCILIATION CHECKS
-- ---------------------------------------------------------

-- Add staging vs core rowcount checks here
-- Example:
-- SELECT
--   (SELECT COUNT(*) FROM staging.throughput_stg) AS staging_count,
--   (SELECT COUNT(*) FROM throughput) AS core_count;


-- ============================================
-- SCHEMA INSPECTION (TEMP)
-- ============================================

-- SELECT
--     table_name,
--     column_name,
--     data_type
-- FROM information_schema.columns
-- WHERE table_schema = 'staging'
--   AND table_name IN ('lots_stg', 'throughput_stg', 'tool_time_stg')
-- ORDER BY table_name, ordinal_position;

-- ============================================
-- TEMP: DOMAIN INSPECTION
-- ============================================

-- SELECT DISTINCT status
-- FROM staging.lots_stg
-- ORDER BY status;

-- SELECT DISTINCT shift
-- FROM staging.operators_stg
-- ORDER BY shift;

-- ===========================================

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'throughput'
ORDER BY ordinal_position;