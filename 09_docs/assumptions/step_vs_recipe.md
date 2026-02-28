# GAP2 – Step vs Recipe Assumption

**Project:** Semiconductor Throughput & Downtime Analysis  
**Phase:** Modeling Assumptions Documentation  
**Status:** Assumption Defined – ETL Implementation Pending  

---

## 1. Context

The source dataset (`throughput_v2.csv`) contains a field:

    step_name

This field appears in:

- Raw CSV (`01_Data/01_Raw_Data/throughput_v2.csv`)
- Staging table (`throughput_csv_stage.step_name`)

Each row in the CSV represents an event-level execution of a manufacturing step (e.g., Diffusion, Implant, Lithography).

The current ETL process loads event data into staging and aggregates to hourly grain for insertion into `public.tool_throughput`.

At present, `step_name` is not yet linked to a warehouse dimension.

---

## 2. Warehouse Entity

The warehouse contains a dimension table:

    public.recipes

This table is intended to represent manufacturing process definitions.

However, the CSV field `step_name` may represent:

- A process step
- A tool operation
- A simplified label
- Or a proxy for a recipe

The semantic relationship between `step_name` and `recipes` is not yet formally defined.

---

## 3. Current Assumption (Provisional)

For the purposes of this project, the following working assumption is adopted:

> Each distinct `step_name` corresponds to one logical recipe entry.

Under this assumption:

- A new record in `public.recipes` will be created per distinct `step_name`
- `recipe_id` in fact tables will reference this generated dimension entry
- Mapping will be deterministic and 1:1

This assumption is provisional and designed to support initial modeling and ETL progression.

---

## 4. Known Risks & Modeling Ambiguities

The following uncertainties remain:

1. `step_name` may represent a broader process category rather than a formal recipe.
2. Multiple tools may execute the same `step_name` under different parameterizations.
3. A true recipe may require:
   - Tool type
   - Parameter set
   - Versioning
   - Process sequence context
4. Future datasets may introduce:
   - Duplicate names with different meanings
   - Case inconsistencies
   - Naming drift over time

These risks imply that the current 1:1 assumption may require normalization later.

---

## 5. ETL Implications (Future Implementation)

The next ETL enhancement will include:

1. Extract distinct `step_name` values from staging.
2. Insert new rows into `public.recipes` where not already present.
3. Create a mapping layer:
   
       step_name → recipe_id

4. Modify the hourly fact load to populate:

       tool_throughput.recipe_id

This will evolve the fact table from:

    (tool_id, hour_start_ts)

to:

    (tool_id, recipe_id, hour_start_ts)

---

## 6. Current State

- Ingestion validated (GAP1 complete)
- Tool mapping implemented
- Recipe mapping not yet implemented
- Assumption documented prior to schema modification

---

## Decision Log

This document records the intentional modeling assumption prior to ETL implementation to ensure:

- Architectural transparency
- Reproducibility
- Explicit acknowledgement of modeling simplifications

Further refinement will occur in GAP2 implementation.