-- Lesson 1: first star schema, then deliberately breaking history.
-- Grain: payments = one row per payment attempt; revenue = settled only.

ALTER WAREHOUSE compute_wh SET
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60;

CREATE DATABASE IF NOT EXISTS de_learning;   -- IF NOT EXISTS = safe to re-run
CREATE SCHEMA IF NOT EXISTS de_learning.raw;
USE SCHEMA de_learning.raw;

CREATE OR REPLACE TABLE customers (
  customer_id INT,
  name        VARCHAR,
  segment     VARCHAR
);

INSERT INTO customers VALUES
  (1, 'Asha',  'retail'),
  (2, 'Bruno', 'smb'),
  (3, 'Chen',  'smb');

CREATE OR REPLACE TABLE payments (
  payment_id  INT,
  customer_id INT,
  paid_on     DATE,
  amount_usd  NUMBER(10,2),
  status      VARCHAR
);

INSERT INTO payments VALUES
  (1, 1, '2026-03-05', 100, 'settled'),
  (2, 2, '2026-03-10', 250, 'settled'),
  (3, 3, '2026-03-15', 300, 'settled'),
  (4, 3, '2026-04-02', 200, 'settled'),
  (5, 1, '2026-08-01', 150, 'settled'),
  (6, 3, '2026-08-20', 400, 'settled'),
  (7, 2, '2026-08-25', 120, 'refunded'),
  (8, 3, '2026-09-10',  50, 'failed');

SELECT c.segment, SUM(p.amount_usd) AS revenue_usd
FROM payments p
JOIN customers c ON p.customer_id = c.customer_id
WHERE p.status = 'settled'
GROUP BY c.segment
ORDER BY c.segment;

UPDATE customers
SET segment = 'enterprise'
WHERE customer_id = 3;

SELECT c.segment, SUM(p.amount_usd) AS revenue_usd
FROM payments p
JOIN customers c ON p.customer_id = c.customer_id
WHERE p.status = 'settled'
  AND p.paid_on < '2026-04-01'   -- March only
GROUP BY c.segment
ORDER BY c.segment;