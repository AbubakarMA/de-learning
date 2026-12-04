USE SCHEMA de_learning.olist_raw;

CREATE OR REPLACE TABLE orders_landing (
  order_id VARCHAR,
  customer_id VARCHAR,
  order_status VARCHAR,
  order_purchase_timestamp VARCHAR,
  order_approved_at VARCHAR,
  order_delivered_carrier_date VARCHAR,
  order_delivered_customer_date VARCHAR,
  order_estimated_delivery_date VARCHAR,
  source_file VARCHAR,
  loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO orders_landing
  (order_id, customer_id, order_status,
   order_purchase_timestamp, order_approved_at,
   order_delivered_carrier_date, order_delivered_customer_date,
   order_estimated_delivery_date, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, $8, METADATA$FILENAME
  FROM @my_s3_olist_stage/olist_orders_dataset.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT COUNT(*) AS orders FROM orders_landing;

SELECT order_status, COUNT(*) AS n
FROM orders_landing
GROUP BY order_status
ORDER BY n DESC;