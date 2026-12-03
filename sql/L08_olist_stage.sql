CREATE SCHEMA IF NOT EXISTS de_learning.olist_raw;
USE SCHEMA de_learning.olist_raw;

CREATE OR REPLACE STAGE my_s3_olist_stage
  URL = 's3://abubakar-de-learning/olist/raw/'
  CREDENTIALS = (AWS_KEY_ID = '<from your password manager>'
                 AWS_SECRET_KEY = '<from your password manager>');

LIST @my_s3_olist_stage;