USE SCHEMA de_learning.raw;

CREATE STAGE IF NOT EXISTS my_stage;

CREATE OR REPLACE TABLE payments_landing (
  payment_id  VARCHAR,   -- everything lands as TEXT, on purpose
  customer_id VARCHAR,
  paid_on     VARCHAR,
  amount_usd  VARCHAR,
  status      VARCHAR,
  source_file VARCHAR,   -- lineage: which file did this row come from?
  loaded_at   TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO payments_landing
  (payment_id, customer_id, paid_on, amount_usd, status, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, METADATA$FILENAME   -- $1..$5 = file columns 1..5
  FROM @my_stage/payments_batch2.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);      -- don't eat the header as data

CREATE OR REPLACE TABLE customer_changes_landing (
  v           VARIANT,   -- a column that holds whole JSON documents
  source_file VARCHAR,
  loaded_at   TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO customer_changes_landing (v, source_file)
FROM (
  SELECT $1, METADATA$FILENAME
  FROM @my_stage/customer_change.json
)
FILE_FORMAT = (TYPE = JSON STRIP_OUTER_ARRAY = TRUE);  -- unwrap [ ] so each object = one row

SELECT * FROM payments_landing;
SELECT v:customer_id::INT AS customer_id, v:segment::VARCHAR AS segment
FROM customer_changes_landing;   -- v:field = reach inside the document; :: = cast


SELECT amount_usd + 1 FROM payments_landing;              -- errors: text + number
SELECT amount_usd::NUMBER(10,2) + 1 FROM payments_landing; -- works: 81, 151, 61, 46