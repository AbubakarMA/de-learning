USE SCHEMA de_learning.olist_raw;

CREATE OR REPLACE TABLE products_landing (
  product_id VARCHAR,
  product_category_name VARCHAR,
  product_name_lenght VARCHAR,
  product_description_lenght VARCHAR,
  product_photos_qty VARCHAR,
  product_weight_g VARCHAR,
  product_length_cm VARCHAR,
  product_height_cm VARCHAR,
  product_width_cm VARCHAR,
  source_file VARCHAR,
  loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO products_landing
  (product_id, product_category_name, product_name_lenght,
   product_description_lenght, product_photos_qty, product_weight_g,
   product_length_cm, product_height_cm, product_width_cm, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, METADATA$FILENAME
  FROM @my_s3_olist_stage/olist_products_dataset.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT COUNT(*) AS products FROM products_landing;

SELECT COUNT(*) AS missing_category
FROM products_landing
WHERE product_category_name IS NULL OR product_category_name = '';