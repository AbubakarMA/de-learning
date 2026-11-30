-- Lesson 3: quality checks. Run after any change to payments or customers_v2.
USE SCHEMA de_learning.raw;

-- Check 1: total settled revenue must be 1400.00
SELECT SUM(amount_usd) AS total_settled
FROM payments
WHERE status = 'settled';

-- Check 2: the point-in-time join must not duplicate payments.
-- 6 settled payments in, 6 rows out.
SELECT COUNT(*) AS joined_rows
FROM payments p
JOIN customers_v2 c
  ON  p.customer_id = c.customer_id
  AND p.paid_on >= c.valid_from
  AND p.paid_on <  c.valid_to
WHERE p.status = 'settled';