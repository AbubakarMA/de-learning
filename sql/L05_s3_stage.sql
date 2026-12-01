-- Lesson 5: the dock moves to S3. Secrets NEVER live in this file.
USE SCHEMA de_learning.raw;

CREATE OR REPLACE STAGE my_s3_stage
  URL = 's3://abubakar-de-learning/raw/'
  CREDENTIALS = (AWS_KEY_ID = '<replace-in-worksheet-only>'
                 AWS_SECRET_KEY = '<replace-in-worksheet-only>');

LIST @my_s3_stage;

-- Replay: the lake is our undo button.
TRUNCATE TABLE payments_landing;

COPY INTO payments_landing
  (payment_id, customer_id, paid_on, amount_usd, status, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, METADATA$FILENAME
  FROM @my_s3_stage/payments_batch2.csv
)
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT COUNT(*) AS rows_reloaded FROM payments_landing;