USE SCHEMA de_learning.olist_raw;

CREATE OR REPLACE TABLE customers_landing (
  customer_id VARCHAR,
  customer_unique_id VARCHAR,
  customer_zip_code_prefix VARCHAR,
  customer_city VARCHAR,
  customer_state VARCHAR,
  source_file VARCHAR,
  loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO customers_landing
  (customer_id, customer_unique_id, customer_zip_code_prefix,
   customer_city, customer_state, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, METADATA$FILENAME
  FROM @my_s3_olist_stage/olist_customers_dataset.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT COUNT(*) AS rows,
       COUNT(DISTINCT customer_id)        AS distinct_order_identities,
       COUNT(DISTINCT customer_unique_id) AS distinct_people
FROM customers_landing;