\# Interview Defense Sheet — evidence-backed answers



Rehearse aloud. Every claim here is reproducible from this repo with one command.



\## 1. Walk me through your pipeline.

S3 data lake → Snowflake external stage → COPY into all-VARCHAR bronze →

dbt silver (TRY\_CAST typing, dedup, quarantine) → gold marts → tests at every

boundary. Two projects: payments\_mart (7 tests) and olist\_mart (32 tests).

Design docs written before code: docs/project1\_design.md, docs/project2\_olist\_design.md.



\## 2. Why land everything as VARCHAR?

Bronze preserves what was said, including mistakes. Typing is a silver decision:

TRY\_CAST plus a quarantine table means a smudged value becomes an auditable row,

not a failed load and not a silent NULL. Bronze = evidence; silver = interpretation.



\## 3. What is the grain of your GMV mart, and why?

One row per (month, customer\_state, English category). Finance asks per state and

category per month; the item grain lives upstream in stg\_order\_items. I declare the

grain in the model header and enforce it with a GROUP BY ... HAVING count>1 test.



\## 4. How do you prevent double counting?

Four guards: dedup by ROW\_NUMBER latest-loaded; grain-uniqueness tests;

relationships tests so joins can't fan out or drop orphans; and conservation tests.

Project 1 taught me the failure mode live: overlapping SCD2 versions turned 290

into 470. The overlap test now fails the build if any validity windows intersect.



\## 5. Tell me about a data quality problem you found.

In real Olist data: 694 delivered orders have impossible stage ordering (a delivery

dated before its carrier handoff), and 23 lack a stage timestamp entirely. Policy:

flag, don't quarantine — the orders and revenue are real, only one field lies.

has\_time\_travel / has\_missing\_stage, duration stats exclude flagged rows.

Also: NULL is not false — my first flag silently dropped 23 rows via WHERE NOT NULL;

COALESCE(..., false) fixed it. Conservation arithmetic caught both.



\## 6. How do you join facts to an SCD2 dimension?

Half-open windows: paid\_on >= valid\_from AND paid\_on < valid\_to. Point-in-time,

no fan-out when windows don't overlap. Non-overlap is a test, not a hope.

Repairs are idempotent: DELETE the entity's rows, INSERT the one true history —

run twice, same result. Plain INSERT appends; that's how Dina got three copies.



\## 7. customer\_id vs customer\_unique\_id?

customer\_id is the identity on ONE order; customer\_unique\_id is the human.

99,441 orders, 96,096 people: 3,345 repeat purchases. Lifetime value and repeat

rate must key on the person; per-order joins key on customer\_id. I keep both.



\## 8. How do you know your numbers are right?

Equations as tests: bronze = silver + quarantine; gold money = silver settled money

to the cent; cross-feed row counts agree (orders 99,441 = customers 99,441);

ingestion counts match the source's published documentation (3,095 sellers,

71 categories, 32,951 products, 112,650 items). GMV total: 15,596,903.09 BRL.



\## 9. Views or tables?

Staging = views: cheap, always fresh, no storage. Marts = tables: computed once per

run, fast for dashboards. Chosen per model via config. Incremental is the next step

for marts that grow daily.



\## 10. What happens if a new order status appears?

The accepted\_values contract fails the build. Eight values locked. A deliberate

loud failure beats a silent leak into Finance's funnel.



\## 11. Late-arriving dimensions?

Unknown bucket now, restate when the dimension arrives — the lake is truth, gold is

a rebuildable projection. Project 1: Dina's CRM row arrived after her payment;

October restated from Unknown to her real tier once history existed.



\## 12. What would you do next / differently?

Storage integration (scoped IAM role) instead of pasted keys; incremental models;

dbt snapshots for native SCD2; orchestration + CI running dbt build on every PR.

And I renamed price\_usd to price\_brl mid-project: currency mislabels are silent

lies; the rename was a breaking change across the DAG and the compiler caught it.

