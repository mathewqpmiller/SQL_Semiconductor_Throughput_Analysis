-- File: load_data.sql
-- Purpose: Load CSVs into PostgreSQL tables (repeatable)

-- Optional: wipe tables for a clean reload (only if safe for your project)
-- TRUNCATE TABLE throughput RESTART IDENTITY CASCADE;

TRUNCATE TABLE throughput RESTART IDENTITY CASCADE;

\copy throughput FROM '/Users/MathewsDataAnalytics/Library/CloudStorage/GoogleDrive-mathewpqmiller@gmail.com/My Drive/Data_Analytics_Command_Center/02_Projects_and_Work/01_Analytics_Projects/SQL_Semiconductor_Throughput_Analysis/01_Data/01_Raw_Data/throughput_v2.csv' CSV HEADER;

SELECT COUNT(*) AS throughput_rows FROM throughput;