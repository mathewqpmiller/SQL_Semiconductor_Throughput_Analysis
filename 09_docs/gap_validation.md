# Gap Validation Report  
**Project:** Semiconductor Throughput & Downtime Analysis  
**Date:** 2026-01-23  
**Phase:** Ingestion & Key Validation  

---

## 1. Objective

Validate successful ingestion of `throughput_v2.csv` and confirm compatibility with modeled fact tables (`public.tool_throughput`).

---

## 2. Initial Issue Encountered

Attempted direct COPY from:

    01_Data/01_Raw_Data/throughput_v2.csv

into:

    public.tool_throughput

Result: COPY failure due to schema mismatch.

---

## 3. Root Cause Analysis

### 3.1 Grain Mismatch

- CSV represents **event-level data**
  - One row per lot step execution
  - Includes `start_ts`, `end_ts`, `duration_seconds`

- `tool_throughput` is designed as an **hourly aggregated fact table**
  - Keyed by:
    - `tool_id`
    - `hour_start_ts`
  - Uses surrogate keys and warehouse structure

Direct load was invalid because:

- Event grain ≠ Hourly grain  
- Column structures differ  

---

### 3.2 Key Mapping Gap

CSV field:

    machine_id

Warehouse table:

    tools.tool_id (surrogate key)

Validation query:

    SELECT COUNT(*) AS unmatched_machine_ids
    FROM (SELECT DISTINCT machine_id FROM throughput_csv_stage) s
    LEFT JOIN public.tools t
      ON t.tool_id = s.machine_id
    WHERE t.tool_id IS NULL;

Result:

    20 unmatched_machine_ids

Conclusion:

- `machine_id` is a **source-system identifier**
- `tool_id` is an **internal warehouse surrogate key**
- No existing mapping between the two

---

## 4. Resolution Implemented

### 4.1 Introduced Staging Table

Created:

    throughput_csv_stage

Schema matches CSV exactly.

Load succeeded:

    200 rows inserted

This confirms:

- Timestamp format valid  
- CSV integrity validated  
- Ingestion process stable  

### 4.2 Seeded Tool Dimension

The `public.tools` dimension was initially empty and was populated using observed `machine_id` values from the staged dataset.

This ensured all source machines had corresponding warehouse tool records.

### 4.3 Implemented Key Mapping Layer

Created:

    public.machine_tool_map

Mapping established between:

    machine_id → tool_id

This enabled deterministic key resolution between source data and warehouse dimensions.

### 4.4 Fact Table Load Executed

Hourly aggregation performed from staging data and inserted into:

    public.tool_throughput

Fact load used:

- staged event timestamps
- hourly bucketing via `date_trunc('hour', start_ts)`
- resolved `tool_id` via `machine_tool_map`

---

## 5. Resulting ETL Flow

    CSV (event grain)
        ↓
    throughput_csv_stage
        ↓
    machine_tool_map (key resolution)
        ↓
    Hourly aggregation
        ↓
    public.tool_throughput (fact table populated)

---

## 6. Status

- Raw ingestion validated  
- Timestamp format validated  
- Schema incompatibility documented  
- Tool dimension seeded  
- Key mapping implemented  
- Hourly fact load completed  
- ETL pipeline operational at baseline level  

---

## 7. Version Impact

No destructive schema changes made.  
Staging layer introduced as non-breaking ETL enhancement.  
Key-mapping layer added to support warehouse grain alignment.