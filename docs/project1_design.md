# Project 1 — Trusted revenue by segment

## 1. Problem

Finance, Growth, and Operations teams currently lack a single, auditable source of truth for merchant payment performance across commercial tiers (`retail`, `smb`, `enterprise`). Today, reporting either conflates failed payment attempts with actual settled funds or attributes historical revenue to a customer's _current_ segment rather than the segment they belonged to at the time of the transaction. Furthermore, because customer CRM records arrive asynchronously from daily payment processor exports, late-arriving customer updates cause silent row drops or misclassifications. As a result, Finance risks misstatements during monthly close, Growth misreads segment trends after mid-period tier upgrades, and Ops lacks reliable visibility into payment failure and refund rates.

## 2. Consumers and their questions

- **Finance:** Needs an auditable monthly close ledger. _Questions:_ What is our gross settled revenue per month? Can every dollar in Gold trace back to a raw payment record and a valid customer state?
- **Growth:** Needs accurate historical commercial tier performance. _Questions:_ How is monthly revenue trending across Retail, SMB, and Enterprise segments over time, accurately reflecting when customers upgraded or downgraded?
- **Ops:** Needs operational health metrics across the payment funnel (failure, refund, and chargeback rates). _Scope boundary:_ Because Ops metrics operate at a daily/attempt-level funnel grain, **Project 1 delivers the monthly revenue mart (`gold.revenue_by_segment`), while the Ops funnel mart is explicitly scoped for Project 2** (one grain per table, always).

## 3. Domain rules

- **Lifecycle:** Every payment follows `attempt` → `authorized` → `settled` (money captured) → optionally `refunded` or `chargebacked` later. Failed attempts never move money, so they are retained in Silver for future Ops reporting without inflating Finance's revenue totals.
- **What counts as revenue:** Only `settled` transactions count toward **gross settled revenue**. Refunds act as contra-revenue (`net = gross − refunds`), and chargebacks are forced refunds plus fees. Gold currently reports **gross settled revenue** (with net revenue scoped as an explicit future column).
- **Segments and time:** Customers belong to commercial tiers (`retail`, `smb`, `enterprise`). Because customers upgrade/downgrade mid-period, revenue must be attributed **as-was** (point-in-time join against SCD Type 2 customer history) rather than _as-is_ (current tier).
- **Feed cadences:** Payment processor data arrives as daily CSV exports, while customer master data arrives as CRM JSON on an independent, asynchronous schedule. Transactions arriving before their corresponding customer record must be preserved and routed to an `Unknown` segment bucket rather than dropped.

## 4. Grain decisions (one row = ...)

- **`raw.payments_landing` (Bronze):** One row per raw record ingested from the daily payment processor CSV export (append-only, preserving exact source payload, batch/file metadata, and `loaded_at` timestamp).
- **`silver.payments`:** One row per unique `payment_id` (representing a single payment attempt). Deduplicated in Silver by keeping the row with the latest `loaded_at` per `payment_id`, typed (`NUMBER(10,2)` for monetary amounts), and standardized.
- **`silver.customers_v2` (Dimension):** One row per customer per validity window (`[valid_from, valid_to)`), tracking historical changes to commercial tier (`retail`, `smb`, `enterprise`) via SCD Type 2. _Layer transition:_ While `customers_v2` physically originates in `raw` (from the sandbox table), conformed typed dimensions belong in Silver; in Project 1, dbt builds `silver.customers_v2` as a bootstrapped Silver model over that source, to be replaced by a native `dbt snapshot` in Project 2.
- **`gold.revenue_by_segment`:** One row per **calendar month** (`revenue_month`, derived from `paid_on`) per **commercial segment** (`retail`, `smb`, `enterprise`, `Unknown`), summarizing gross settled revenue and settled transaction counts.

## 5. Invariants that must always hold

- **Completeness / Quarantine Conservation:** `count(raw.payments_landing) == count(silver.payments) + count(quarantine.payments)` (when evaluated prior to deduplication, or accounting for exact duplicate logs—every ingested record is either clean or explicitly quarantined with zero silent drops).
- **Quarantine Isolation & Traceability:** Quarantined rows never appear in Gold (`silver.payments` and `quarantine.payments` are strictly disjoint on `payment_id`), and every row in `quarantine.payments` carries a non-null `quarantine_reason`.
- **Primary Key Uniqueness:** `payment_id` is strictly unique in `silver.payments`; `(customer_id, valid_from)` is unique with non-overlapping half-open intervals in `silver.customers_v2`; `(revenue_month, segment)` is unique in `gold.revenue_by_segment`.
- **No Join Fan-Out (Half-Open Boundary Rule):** Left-joining `silver.payments` to `silver.customers_v2` uses half-open interval logic (`paid_on >= valid_from AND paid_on < valid_to`—the hotel check-in/check-out rule) so boundary timestamps never double-count across adjacent versions, preserving `count(joined) == count(silver.payments)`.
- **Exact Financial Reconciliation (Sum Conservation):** Because amounts are stored as exact `NUMBER(10,2)` decimals, `sum(amount) in gold.revenue_by_segment == sum(amount) in silver.payments WHERE status = 'settled'` with **zero** tolerance (`diff == 0.00`).
- **Non-Negativity:** Gross settled revenue and settled transaction counts must always be `>= 0`.

## 6. Assumptions and open questions

- **Dina's pre-history & `Unknown` restatement:** If a customer transacts before their first CRM JSON snapshot arrives, those transactions route to `Unknown` in Gold. Because Gold is a derived layer and the lake is truth, **every pipeline rebuild restates `Unknown` rows automatically** once late-arriving CRM dimensions land. Freezing closed accounting periods is handled strictly by **Finance policy** (via accounting adjusting entries), not by preventing the pipeline from recomputing truth.
- **`paid_on` vs. `settled_on`:** Card networks settle on a lag (T+1, T+2), so the payment date (`paid_on`) differs from the bank settlement date (`settled_on`). Because the source CSV only provides `paid_on`, Gold aggregates monthly revenue by `paid_on` as a documented assumption, while raising a schema request with the payment processor as a formal data-contract change to add `settled_on` in a future version.
- **Future Net Revenue / Refund Attribution (Policy Proposal for Finance Sign-Off):** When `net_revenue` is added in a future release, refunds will be recognized in the **refund period** (never restating closed months) but attributed to the commercial segment **as-was at the original `paid_on` date** so segment performance reflects the original sale that generated the refund. _Open question:_ Pending formal sign-off from Finance before implementing `net_revenue`.
