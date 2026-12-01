CREATE SCHEMA IF NOT EXISTS de_learning.gold;

CREATE OR REPLACE TABLE de_learning.silver.customer_changes AS
SELECT v:customer_id::INT   AS customer_id,
       v:name::VARCHAR      AS name,
       v:segment::VARCHAR   AS segment,
       v:changed_at::DATE   AS changed_at
FROM de_learning.raw.customer_changes_landing;   -- expect 2 rows

UPDATE de_learning.raw.customers_v2 c
SET valid_to = f.changed_at
FROM de_learning.silver.customer_changes f
WHERE c.customer_id = f.customer_id
  AND c.valid_to = '9999-12-31'
  AND c.segment <> f.segment;                    -- expect 0 rows: Chen is ALREADY enterprise

INSERT INTO de_learning.raw.customers_v2 (customer_id, name, segment, valid_from, valid_to)
SELECT f.customer_id, c.name, f.segment, f.changed_at, '9999-12-31'
FROM de_learning.silver.customer_changes f
JOIN de_learning.raw.customers_v2 c
  ON c.customer_id = f.customer_id AND c.valid_to = '9999-12-31'
WHERE c.segment <> f.segment;                    -- expect 0 rows

INSERT INTO de_learning.raw.customers_v2 (customer_id, name, segment, valid_from, valid_to)
SELECT f.customer_id, f.name, f.segment, f.changed_at, '9999-12-31'
FROM de_learning.silver.customer_changes f
LEFT JOIN de_learning.raw.customers_v2 c ON c.customer_id = f.customer_id
WHERE c.customer_id IS NULL;                     -- expect 1 row: Dina


CREATE OR REPLACE TABLE de_learning.gold.revenue_by_segment AS
SELECT DATE_TRUNC('month', p.paid_on) AS month,   -- grain: one row per month per segment
       c.segment,
       SUM(p.amount_usd) AS revenue_usd
FROM de_learning.silver.payments p
JOIN de_learning.raw.customers_v2 c
  ON  p.customer_id = c.customer_id
  AND p.paid_on >= c.valid_from
  AND p.paid_on <  c.valid_to
WHERE p.status = 'settled'
GROUP BY 1, 2;                                   -- expect 2 rows: retail 80, enterprise 150


SELECT SUM(amount_usd)  FROM de_learning.silver.payments WHERE status = 'settled';  -- 290
SELECT SUM(revenue_usd) FROM de_learning.gold.revenue_by_segment;     


SELECT p.payment_id, p.customer_id, p.paid_on, p.amount_usd
FROM de_learning.silver.payments p
LEFT JOIN de_learning.raw.customers_v2 c
  ON  p.customer_id = c.customer_id
  AND p.paid_on >= c.valid_from AND p.paid_on < c.valid_to
WHERE c.customer_id IS NULL AND p.status = 'settled';   -- payment 11: Dina, Oct 7


INSERT INTO de_learning.raw.customers_v2 VALUES
  (4, 'Dina', 'unknown', '1900-01-01', '2026-11-02');


CREATE SCHEMA IF NOT EXISTS de_learning.gold;

CREATE OR REPLACE TABLE de_learning.silver.all_payments AS
SELECT payment_id, customer_id, paid_on, amount_usd, status
FROM de_learning.raw.payments
UNION ALL
SELECT payment_id, customer_id, paid_on, amount_usd, status
FROM de_learning.silver.payments;

CREATE OR REPLACE VIEW de_learning.gold.revenue_by_segment AS
SELECT
  COALESCE(c.segment, 'Unknown') AS segment,   -- no match? visible, not deleted
  SUM(p.amount_usd) AS revenue_usd
FROM de_learning.silver.all_payments p
LEFT JOIN de_learning.raw.customers_v2 c
  ON  p.customer_id = c.customer_id
  AND p.paid_on >= c.valid_from
  AND p.paid_on <  c.valid_to
WHERE p.status = 'settled'
GROUP BY segment;

SELECT * FROM de_learning.gold.revenue_by_segment ORDER BY segment;

INSERT INTO de_learning.raw.customers_v2 VALUES
  (4, 'Dina', 'smb', '2026-01-01', '9999-12-31');