-- GAP1: timestamps must be present for all rows
SELECT
  COUNT(*) AS total_rows,
  COUNT(start_ts) AS non_null_start,
  COUNT(end_ts) AS non_null_end,
  COUNT(*) - COUNT(start_ts) AS null_start_rows,
  COUNT(*) - COUNT(end_ts) AS null_end_rows
FROM throughput;

-- GAP1: no negative durations
SELECT
  COUNT(*) AS negative_duration_rows
FROM throughput
WHERE end_ts < start_ts;
