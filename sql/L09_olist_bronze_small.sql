USE SCHEMA de_learning.olist_raw;

-- 1. Sellers Landing (Bronze)
CREATE OR REPLACE TABLE sellers_landing (
  seller_id VARCHAR,
  seller_zip_code_prefix VARCHAR,
  seller_city VARCHAR,
  seller_state VARCHAR,
  source_file VARCHAR,
  loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO sellers_landing
  (seller_id, seller_zip_code_prefix, seller_city, seller_state, source_file)
FROM (
  SELECT $1, $2, $3, $4, METADATA$FILENAME
  FROM @my_s3_olist_stage/olist_sellers_dataset.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

-- 2. Category Translation Landing (Bronze)
CREATE OR REPLACE TABLE category_translation_landing (
  product_category_name VARCHAR,
  product_category_name_english VARCHAR,
  source_file VARCHAR,
  loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO category_translation_landing
  (product_category_name, product_category_name_english, source_file)
FROM (
  SELECT $1, $2, METADATA$FILENAME
  FROM @my_s3_olist_stage/product_category_name_translation.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT COUNT(*) AS seller_count FROM sellers_landing;
SELECT COUNT(*) AS translation_count FROM category_translation_landing;