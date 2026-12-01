CREATE SCHEMA IF NOT EXISTS de_learning.silver;

CREATE OR REPLACE TABLE de_learning.silver.payments AS
SELECT
  TRY_CAST(payment_id  AS INT)          AS payment_id,
  TRY_CAST(customer_id AS INT)          AS customer_id,
  TRY_CAST(paid_on     AS DATE)         AS paid_on,
  TRY_CAST(amount_usd  AS NUMBER(10,2)) AS amount_usd,
  status, source_file, loaded_at
FROM de_learning.raw.payments_landing
WHERE TRY_CAST(payment_id  AS INT)          IS NOT NULL
  AND TRY_CAST(customer_id AS INT)          IS NOT NULL
  AND TRY_CAST(paid_on     AS DATE)         IS NOT NULL
  AND TRY_CAST(amount_usd  AS NUMBER(10,2)) IS NOT NULL;

CREATE OR REPLACE TABLE de_learning.silver.payments_quarantine AS
SELECT *, 'failed typing' AS reason
FROM de_learning.raw.payments_landing
WHERE TRY_CAST(payment_id  AS INT)          IS NULL
   OR TRY_CAST(customer_id AS INT)          IS NULL
   OR TRY_CAST(paid_on     AS DATE)         IS NULL
   OR TRY_CAST(amount_usd  AS NUMBER(10,2)) IS NULL;



INSERT INTO de_learning.raw.payments_landing
  (payment_id, customer_id, paid_on, amount_usd, status, source_file)
VALUES ('13', '4', '2026-10-11', 'abc', 'settled', 'smudged_form.csv');


SELECT COUNT(*) AS bronze FROM de_learning.raw.payments_landing;          -- 5
SELECT COUNT(*) AS silver FROM de_learning.silver.payments;              -- 4
SELECT COUNT(*) AS quarantine FROM de_learning.silver.payments_quarantine; -- 1