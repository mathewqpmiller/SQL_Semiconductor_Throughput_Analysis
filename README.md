# SQL Semiconductor Throughput & Downtime Analysis

## Overview

This project analyzes semiconductor manufacturing throughput, cycle time variability, and equipment downtime using SQL, Python, and structured analytics workflows.  
The goal is to identify operational bottlenecks, quantify performance variability, and produce KPI-ready datasets for downstream visualization and decision support.

---

## Objectives

- Measure throughput performance across tools and time  
- Identify bottlenecks and underperforming equipment  
- Analyze cycle time distribution and variance  
- Evaluate downtime impact on production output  
- Produce standardized KPI tables for reporting  

---

## Tech Stack

- SQL (core transformations and analysis)
- Python (data inspection, KPI derivation, validation)
- Jupyter Notebooks
- CSV datasets (simulated manufacturing data)

---

## Repository Structure

01_Data/  
  ├── 01_Raw_Data/  
  └── 02_Processed_Data/  

02_SQL/  
  ├── 00_Schema/  
  ├── 01_Exploratory/  
  └── 02_Analytical/  

03_notebooks_or_queries/  
04_scripts/  
05_visuals/  
06_dashboard/ (if applicable)  
07_data_generation/  
08_output/  
09_docs/  

---

## ETL GAP2 Pre-Flight Decisions

- Raw data source-of-truth: `01_Data/01_Raw_Data`
- Target schema: `fab`
- Run method: `psql` execution scripts
- Staging reload strategy: `TRUNCATE + reload`

**Notes**

- Raw CSV files are treated as immutable inputs.
- All core tables will live in the `fab` schema.
- ETL runs are executed via psql scripts for reproducibility.
- Staging loads are rerunnable by truncating staging tables before reload.

---

## Data Sources

Synthetic datasets representing:

- tools  
- lots  
- operators  
- throughput  
- downtime events  
- tool time and cycle metrics  

---

## Schema Overview

The database follows a simplified manufacturing analytics model built in PostgreSQL.

### Dimension Tables

- tools  
- recipes  
- operators  
- shifts  
- fault_codes  

### Fact / Event Tables

- tool_events (state changes: RUN / IDLE / DOWN)  
- tool_throughput (hourly aggregated throughput)  
- downtime_events (fault-attributed downtime)  
- lot_history (cycle time tracking)  

This schema supports:

- Throughput KPI calculation (LPH)  
- Downtime attribution analysis  
- Cycle time distribution analysis  
- Bottleneck identification  

Full column definitions are available in:  
09_docs/DATA_DICTIONARY.md

---

## Workflow

1. Generate or ingest raw manufacturing datasets  
2. Define relational schema and load data  
3. Perform exploratory SQL analysis  
4. Build analytical transformations and KPI logic  
5. Validate results in notebooks  
6. Export structured outputs for visualization/reporting  

---

## Current Status

Foundational pipeline established:

- Base schema defined  
- Synthetic data generated  
- Ingestion pipeline validated  
- Staging layer implemented  
- Key-mapping layer implemented  
- Hourly throughput fact table operational  
- Initial analytical notebooks created  

---

## Key Outputs (in progress)

- Throughput by tool (LPH)  
- Cycle time distributions  
- Bottleneck rankings  
- Downtime summaries  
- KPI master table  

---

## Outputs

Canonical output directory: /08_output/

Purpose:  
Contains all finalized analytical deliverables produced by this project.

Includes:

- Final tables used for reporting  
- Production-ready visualizations  
- Exported datasets  
- KPI summary artifacts  

Generation sources:

- SQL: /02_SQL/02_Analytical/  
- Notebooks: /03_notebooks_or_queries/  
- Scripts: /04_scripts/  

---

## Assumptions & Constraints

See:  
09_docs/ASSUMPTIONS_AND_CONSTRAINTS.md

---

## How to Run (Initial)

1. Load raw data from /01_Data/01_Raw_Data/  
2. Execute schema from /02_SQL/00_Schema/schema.sql  
3. Run analytical queries or notebooks  
4. Review outputs in /08_output/  

(Detailed execution order will be documented as the pipeline stabilizes.)

---

## Future Work

- Dashboard layer (Power BI / Tableau)  
- Production-grade schema constraints  
- Automated KPI refresh pipeline  
- Advanced bottleneck modeling  

---

## Author

Mathew Miller  
Data Analytics & Operations Analytics Focus