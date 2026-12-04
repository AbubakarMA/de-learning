USE SCHEMA de_learning.olist_raw;

TRUNCATE TABLE sellers_landing;
COPY INTO sellers_landing
  (seller_id, seller_zip_code_prefix, seller_city, seller_state, source_file)
FROM (SELECT $1, $2, $3, $4, METADATA$FILENAME
      FROM @my_s3_olist_stage/olist_sellers_dataset.csv)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');

TRUNCATE TABLE category_translation_landing;
COPY INTO category_translation_landing
  (product_category_name, product_category_name_english, source_file)
FROM (SELECT $1, $2, METADATA$FILENAME
      FROM @my_s3_olist_stage/product_category_name_translation.csv)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');

TRUNCATE TABLE orders_landing;
COPY INTO orders_landing
  (order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at,
   order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date, source_file)
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, $8, METADATA$FILENAME
      FROM @my_s3_olist_stage/olist_orders_dataset.csv)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');

TRUNCATE TABLE order_items_landing;
COPY INTO order_items_landing
  (order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value, source_file)
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, METADATA$FILENAME
      FROM @my_s3_olist_stage/olist_order_items_dataset.csv)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');

TRUNCATE TABLE products_landing;
COPY INTO products_landing
  (product_id, product_category_name, product_name_lenght, product_description_lenght,
   product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm, source_file)
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, METADATA$FILENAME
      FROM @my_s3_olist_stage/olist_products_dataset.csv)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');

TRUNCATE TABLE customers_landing;
COPY INTO customers_landing
  (customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state, source_file)
FROM (SELECT $1, $2, $3, $4, $5, METADATA$FILENAME
      FROM @my_s3_olist_stage/olist_customers_dataset.csv)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');


SELECT MIN(LENGTH(order_id)) AS min_len, MAX(LENGTH(order_id)) AS max_len
FROM orders_landing;

SELECT COUNT(*) AS orders FROM orders_landing;
SELECT COUNT(*) AS items  FROM order_items_landing;


SELECT order_id
FROM de_learning.dbt_dev_olist.stg_orders
WHERE status = 'shipped'
LIMIT 1;

INSERT INTO de_learning.olist_raw.orders_landing (
  order_id, customer_id, order_status,
  order_purchase_timestamp, order_approved_at,
  order_delivered_carrier_date, order_delivered_customer_date,
  order_estimated_delivery_date, source_file, loaded_at
)
SELECT
  order_id, customer_id, 'delivered',
  purchased_at::varchar, approved_at::varchar,
  delivered_carrier_at::varchar, CURRENT_TIMESTAMP()::varchar,
  estimated_delivery_at::varchar, 'correction_batch.csv', CURRENT_TIMESTAMP()
FROM de_learning.dbt_dev_olist.stg_orders
WHERE order_id = '21533e635256523fb56f1ce0d97439b9';


SELECT COUNT(*) FROM de_learning.dbt_dev_olist.mart_fulfillment_funnel;

DELETE FROM de_learning.olist_raw.orders_landing
WHERE source_file = 'correction_batch.csv';

SELECT COUNT(*) FROM de_learning.dbt_dev_olist.mart_fulfillment_funnel;