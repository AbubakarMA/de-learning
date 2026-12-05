# de-learning — Data Engineering Portfolio

**Abubakar Mamudu Alutiba** — data analyst (M&E, payments reconciliation, QA)
building end-to-end data pipelines.
`Snowflake · dbt · AWS S3 · Git/GitHub · GitHub Actions · SQL · Python`

Two complete pipelines, each **designed before it was built**, each guarded by
tests that fail loudly. Design docs in `docs/`, hand-built SQL history in `sql/`.
No secrets in code.

---

## Project 1 — payments_mart (payments processor, synthetic)

Medallion: append-only bronze → typed silver + quarantine → **SCD2 customer
dimension** (half-open validity windows) → gold revenue mart.

- **7 tests**, incl. row conservation (bronze = silver + quarantine), dimension
  non-overlap, and gold↔silver money reconciliation.
- Documented decisions: grain-per-consumer, point-in-time joins, idempotent
  delete-then-insert repairs, Unknown-bucket policy for late arrivals.

## Project 2 — olist_mart (Brazilian e-commerce, real data)

99,441 orders · 112,650 items · 32,951 products · 96,096 distinct people.
**8 models, 32 tests.** Two gold marts:

- `mart_fulfillment_funnel` — 96,478 delivered orders, lifecycle durations,
  lateness vs promised day. Built as an **incremental merge** model
  (`loaded_at` watermark + upsert), proven with a simulated correction batch.
- `mart_gmv_monthly` — **15,596,903.09 BRL** realized GMV per month × state ×
  English category, reconciled to silver item money to the cent.
- `sellers_snapshot` — **dbt snapshot** (check strategy) giving hash-based SCD2
  history on a source that provides no update timestamp.

### Real source defects — found, measured, policy'd (never hidden)

| Defect                                    | Count       | Policy                                                            |
| ----------------------------------------- | ----------- | ----------------------------------------------------------------- |
| Impossible stage ordering ("time travel") | 694         | flagged `has_time_travel`, retained, excluded from duration stats |
| Missing a lifecycle timestamp             | 23          | `has_missing_stage` bucket (NULL ≠ false → `COALESCE`)            |
| Uncategorized products                    | 610         | LEFT JOIN + `unknown`, never deleted                              |
| CSV enclosure quotes loaded as data       | 34-byte ids | fixed at load with `FIELD_OPTIONALLY_ENCLOSED_BY`                 |

Grain traps handled: `customer_id` (per-order) vs `customer_unique_id` (person);
order grain vs order-item grain; composite PK `(order_id, order_item_id)`.

## CI/CD — the robot that guards the door

`.github/workflows/ci.yml` runs `dbt build` on every pull request. A broken test
turns the check **red and blocks the merge**; the fix turns it **green**.
Credentials are supplied via GitHub **repository secrets** — never in code.

## Security note (documented attempt)

A scoped IAM **storage integration** (read-only role, external-ID handshake) was
designed to retire pasted keys. It was blocked by an org-level **Service Control
Policy** in the managed AWS account. The full evidence trail and clean rollback
are in `docs/storage_integration_attempt.md`. Service was restored; the lesson is
in the repo, not swept under the rug.

## How to run

```bash
source .venv/Scripts/activate              # Windows Git Bash
cd payments_mart && dbt debug && dbt run && dbt test
cd ../olist_mart   && dbt debug && dbt run --full-refresh && dbt test
```
