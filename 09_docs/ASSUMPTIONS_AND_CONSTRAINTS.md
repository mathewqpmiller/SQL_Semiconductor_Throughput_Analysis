# Purpose

This document defines the modeling assumptions, analytical boundaries, and data-governance rules that guide this project. These constraints ensure transparency, reproducibility, and correct interpretation of results.

## 1. Modeling Assumptions
These assumptions define the operational abstraction used to simulate and analyze fab performance.

### 1.1 Tool State Modeling

* Tool states are standardized to three values: RUN, IDLE, DOWN.

* Transitional micro-states (e.g., warm-up, standby, engineering hold) are not modeled.

### 1.2 Tool Independence

* Tools are treated as operationally independent units.
  
* No upstream or downstream process coupling is modeled (e.g., queue spillover effects are simplified to WIP stacking).

### 1.3 Recipe Behavior

* Recipes are assumed to perform consistently across tools.
  
* Chamber offsets, tuning drift, and lot-to-lot variability are not modeled.

### 1.4 Shift Structure

* Shifts are modeled as clean 12-hour blocks.

* Handoff overlap, partial coverage, and relief windows are not represented.

### 1.5 Maintenance Representation

* Preventive maintenance is not explicitly modeled.

* Downtime reflects corrective or unplanned events unless otherwise specified.

### 1.6 WIP and Routing Simplification

* Lot flow is modeled as single-step transitions.

* Full routing complexity, rework loops, and multi-stage queuing are intentionally excluded.

## 2. Analytical Constraints

These constraints define the scope of inference for findings and recommendations.

* Results are intended for operational insight and diagnostic learning, not production scheduling.

* KPIs such as OEE are treated as proxies, not certified manufacturing metrics.

* Bottleneck identification reflects observed throughput limitation, not formal theory-of-constraints certification.

## 3. Data Governance Assumptions

These rules define how data issues are handled during ingestion and cleaning.

### 3.1 Timestamp Integrity

* Missing or malformed timestamps are treated as logging defects.

* Records with unrecoverable time data are excluded from time-based metrics.

### 3.2 Duration Validation

* Zero or negative durations are classified as invalid and removed.

* Extremely long durations are reviewed for plausibility before inclusion.

### 3.3 State Normalization

* All tool states are normalized to RUN / IDLE / DOWN.

* Variant labels are treated as semantic duplicates.

### 3.4 Reference Integrity

* Fault codes, tools, recipes, and operators must exist in their respective dimension tables.

* Orphaned references are either remapped or excluded from KPI calculations.

## 4. Interpretation Guardrails

Readers should interpret results with the following in mind:

* Findings describe system behavior under modeled conditions, not a full fab replica.

* Improvement opportunities are directional, not prescriptive engineering mandates.

* The project emphasizes analytical method and diagnostic logic over perfect operational fidelity.

## 5. Revision Control

* Version: v1.0

* Owner: Mathew Miller

* Last Updated: [15-Jan-2026]

All changes to assumptions must be logged here to preserve analytical consistency.