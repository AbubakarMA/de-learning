# \# de-learning — Data Engineering Portfolio

# 

# \*\*Abubakar Muhammad Alutiba\*\* — data analyst (M\&E, QA automation) transitioning to data engineering.

# Stack: Snowflake · dbt · AWS S3 · Git/GitHub · SQL · Python.

# 

# Two end-to-end pipelines, each designed before it was built, each tested against

# its own invariants. Design docs live in `docs/`; hand-built SQL history in `sql/`.

# 

# \## Project 1 — payments\_mart (payments processor, synthetic)

# Medallion pipeline: append-only bronze → typed silver with quarantine →

# SCD2 customer dimension (half-open validity windows) → gold revenue mart.

# \*\*7 tests\*\*, including row conservation (bronze = silver + quarantine),

# dimension non-overlap, and gold-to-silver money reconciliation.

# Key decisions documented: grain per consumer, point-in-time joins,

# idempotent delete-then-insert repairs, Unknown-bucket policy for late arrivals.

# 

# \## Project 2 — olist\_mart (Brazilian e-commerce, real data)

# 99,441 orders · 112,650 order items · 32,951 products · 96,096 distinct customers.

# \*\*8 models, 32 tests.\*\* Two gold marts:

# \- `mart\_fulfillment\_funnel`: 96,478 delivered orders, lifecycle durations,

# &#x20; lateness vs the promised delivery day.

# \- `mart\_gmv\_monthly`: \*\*15,596,903.09 BRL\*\* realized GMV per month × state ×

# &#x20; English category, reconciled to silver item money to the cent.

# 

# Real source defects found and policy'd (not hidden):

# \- 694 delivered orders with impossible stage ordering → flagged `has\_time\_travel`,

# &#x20; retained, excluded from duration statistics.

# \- 23 delivered orders missing a stage timestamp → `has\_missing\_stage` bucket

# &#x20; (NULL is not false; flags use COALESCE).

# \- 610 uncategorized products → LEFT JOIN + `unknown` category, never deleted.

# 

# Grain traps handled: `customer\_id` is per-order, `customer\_unique\_id` is the person;

# order grain vs order-item grain; composite PK (order\_id, order\_item\_id).

# Guards: `relationships` tests (no orphan joins), grain uniqueness, money conservation.

# 

# \## How to run

# ```bash

# source .venv/Scripts/activate        # Windows Git Bash

# cd payments\_mart \&\& dbt debug \&\& dbt run \&\& dbt test

# cd ../olist\_mart   \&\& dbt debug \&\& dbt run \&\& dbt test

