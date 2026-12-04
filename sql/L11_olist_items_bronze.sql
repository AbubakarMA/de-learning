USE SCHEMA de_learning.olist_raw;

CREATE OR REPLACE TABLE order_items_landing (
  order_id VARCHAR,
  order_item_id VARCHAR,
  product_id VARCHAR,
  seller_id VARCHAR,
  shipping_limit_date VARCHAR,
  price VARCHAR,
  freight_value VARCHAR,
  source_file VARCHAR,
  loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO order_items_landing
  (order_id, order_item_id, product_id, seller_id, 
   shipping_limit_date, price, freight_value, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, METADATA$FILENAME
  FROM @my_s3_olist_stage/olist_order_items_dataset.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT COUNT(*) AS items FROM order_items_landing;