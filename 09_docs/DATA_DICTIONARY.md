# Data Dictionary

Status: Draft (v1)
Schema source of truth: 02_SQL/00_Schema/schema.sql
This document will be expanded as KPI logic stabilizes.

Project: SQL Semiconductor Throughput & Downtime Analysis  
Dialect: PostgreSQL

This document defines the core tables and columns used in the analytical model.  
`schema.sql` remains the source of truth for structural definitions.

---

## Dimension Tables

### tools

| Column | Type | Description |
|--------|------|------------|
| tool_id | BIGSERIAL (PK) | Unique tool identifier |
| tool_name | TEXT | Unique tool name |
| tool_type | TEXT | Tool category (e.g., etch, diffusion) |
| tool_group | TEXT | Logical grouping |
| area | TEXT | Fab area |
| is_active | BOOLEAN | Tool active flag |
| created_at | TIMESTAMPTZ | Record creation timestamp |

---

### recipes

| Column | Type | Description |
|--------|------|------------|
| recipe_id | BIGSERIAL (PK) | Unique recipe ID |
| recipe_name | TEXT | Unique recipe name |
| process_step | TEXT | Manufacturing step |
| complexity_tier | SMALLINT | Relative complexity (1–3) |
| nominal_lph | NUMERIC | Expected baseline throughput |
| created_at | TIMESTAMPTZ | Record creation timestamp |

---

### shifts

| Column | Type | Description |
|--------|------|------------|
| shift_id | SMALLSERIAL (PK) | Shift identifier |
| shift_name | TEXT | Shift label (Day/Night) |
| start_time | TIME | Shift start |
| end_time | TIME | Shift end |
| shift_length_hr | SMALLINT | Duration in hours |
| created_at | TIMESTAMPTZ | Record creation timestamp |

---

## Fact / Event Tables

### tool_events

Represents state changes (RUN / IDLE / DOWN) across time.

| Column | Type | Description |
|--------|------|------------|
| tool_event_id | BIGSERIAL (PK) | Event identifier |
| tool_id | BIGINT (FK) | References tools |
| event_start_ts | TIMESTAMPTZ | Event start |
| event_end_ts | TIMESTAMPTZ | Event end |
| tool_state | TEXT | RUN / IDLE / DOWN |
| recipe_id | BIGINT (FK) | Associated recipe |
| operator_id | BIGINT (FK) | Associated operator |
| shift_id | SMALLINT (FK) | Associated shift |

---

### tool_throughput

Aggregated throughput grain (hourly or shift-based).

| Column | Type | Description |
|--------|------|------------|
| throughput_id | BIGSERIAL (PK) | Throughput row ID |
| tool_id | BIGINT (FK) | Tool reference |
| hour_start_ts | TIMESTAMPTZ | Hourly anchor |
| shift_date | DATE | Optional shift rollup |
| lots_processed | INTEGER | Lots processed |
| wafers_processed | INTEGER | Wafers processed |
| run_time_min | NUMERIC | Run time minutes |
| idle_time_min | NUMERIC | Idle time minutes |
| down_time_min | NUMERIC | Downtime minutes |
| lph | NUMERIC | Lots per hour |

---

### downtime_events

Detailed downtime attribution.

| Column | Type | Description |
|--------|------|------------|
| downtime_event_id | BIGSERIAL (PK) | Downtime ID |
| tool_id | BIGINT (FK) | Tool reference |
| fault_code | TEXT (FK) | Fault category |
| downtime_start_ts | TIMESTAMPTZ | Start time |
| downtime_end_ts | TIMESTAMPTZ | End time |
| is_planned | BOOLEAN | Planned vs unplanned |

---

### lot_history

Tracks lot movement for cycle time analysis.

| Column | Type | Description |
|--------|------|------------|
| lot_event_id | BIGSERIAL (PK) | Event ID |
| lot_id | TEXT | Lot identifier |
| tool_id | BIGINT (FK) | Tool reference |
| move_in_ts | TIMESTAMPTZ | Move-in time |
| move_out_ts | TIMESTAMPTZ | Move-out time |
| wafers_in_lot | INTEGER | Lot size |