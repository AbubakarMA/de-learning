# de-learning

My data engineering learning project.

## Lessons
- sql/L01_payments.sql — first star schema; deliberately breaking history with UPDATE
- sql/L02_fix_history.sql — SCD Type 2 fix: customer versions with validity dates
-  Local Git workflow (lesson 4)

## Grain
payments = one row per payment attempt. Revenue counts settled only.

## Stack
Snowflake (so far). Coming: S3, dbt.
