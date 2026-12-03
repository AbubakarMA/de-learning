\# Project 2 — Olist Marketplace Analytics



\## 1. Problem

Olist Operations and Finance teams need a trusted view of order fulfillment, seller performance, and Gross Merchandise Value (GMV). Today, data is scattered across 8 CSVs. Because orders contain items from multiple sellers, and orders move through a multi-day lifecycle (purchased -> shipped -> delivered), simple queries either double-count revenue or miscalculate delivery times. Furthermore, sellers change locations and products need translation from Portuguese to English.



\## 2. Consumers and their questions

\- \*\*Operations:\*\* Needs the fulfillment funnel. \*Questions: How long does it take from order approval to delivery? Which states have the highest delay rates?\*

\- \*\*Finance:\*\* Needs monthly GMV. \*Questions: What is our total settled revenue (price + freight) per month, by product category and state?\*

\- \*\*Growth:\*\* Needs seller performance. \*Questions: Which sellers have the highest cancellation rates?\*



\## 3. Domain Rules

\- \*\*Lifecycle:\*\* Orders move through statuses. Only `delivered` and `shipped` count toward realized GMV. `canceled` orders must be excluded from financial totals but kept for ops metrics.

\- \*\*Revenue (GMV):\*\* GMV is calculated at the \*\*Order Item\*\* grain (`price` + `freight\_value`), not the Order grain.

\- \*\*Installments:\*\* Payments are split into installments. Summing the `payment\_value` across all installments for an order must equal the order's total cost.

\- \*\*Language:\*\* Product categories are stored in Portuguese (`portuguese` column) but must be reported in English (`english` column) using the translation table.



\## 4. Grain Decisions

\- \*\*Bronze:\*\* 1 row per raw CSV record (append-only).

\- \*\*Silver (Orders):\*\* 1 row per order (status, dates, customer\_id).

\- \*\*Silver (Order Items):\*\* 1 row per item inside an order (price, freight, product\_id, seller\_id).

\- \*\*Silver (Customers):\*\* 1 row per customer per location state (SCD2 if they move).

\- \*\*Gold (Fulfillment Funnel):\*\* 1 row per order, with calculated days between lifecycle stages.

\- \*\*Gold (Monthly GMV):\*\* 1 row per month, per state, per English product category.



\## 5. Invariants

\- \*\*GMV Conservation:\*\* Sum of GMV in Gold == Sum of (price + freight\_value) in Silver Order Items for non-canceled orders.

\- \*\*Payment Reconciliation:\*\* Sum of payment installments == Sum of order item costs (within 1 cent tolerance).

\- \*\*No Orphaned Items:\*\* Every Order Item must link to a valid Order and a valid Seller.

