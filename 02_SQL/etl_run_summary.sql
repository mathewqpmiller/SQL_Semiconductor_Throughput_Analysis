-- =========================================================
-- File: etl_run_summary.sql
-- Purpose: Produce ETL run summary outputs for reconciliation and audit review
-- Run Method: psql
-- Rerunnable: Yes
-- Output Type: Rowcount checks, reconciliation summaries, exception visibility
-- =========================================================

-- ---------------------------------------------------------
-- STAGING VS CORE ROWCOUNT SUMMARY
-- ---------------------------------------------------------

-- SELECT 'tools' AS table_name,
--        (SELECT COUNT(*) FROM staging.tools_stg) AS staging_rows,
--        (SELECT COUNT(*) FROM fab.tools) AS core_rows;

-- SELECT 'tool_throughput' AS table_name,
--        (SELECT COUNT(*) FROM staging.tool_throughput_stg) AS staging_rows,
--        (SELECT COUNT(*) FROM fab.tool_throughput) AS core_rows;

-- ---------------------------------------------------------
-- EXCEPTION SUMMARY
-- ---------------------------------------------------------

-- Example placeholder for reject tracking
-- SELECT *
-- FROM fab.etl_rejects
-- ORDER BY reject_ts DESC;

-- ---------------------------------------------------------
-- ETL RUN STATUS SNAPSHOT
-- ---------------------------------------------------------

-- SELECT
--     CURRENT_TIMESTAMP AS run_timestamp,
--     'SUCCESS' AS run_status,
--     'Manual summary placeholder' AS notes;

-- End of run summary script