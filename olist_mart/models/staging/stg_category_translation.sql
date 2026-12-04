-- Staging model: translating Portuguese categories to English.
-- Grain: 1 row per category.
select
    product_category_name as category_portuguese,
    product_category_name_english as category_english
from {{ source('olist_raw', 'category_translation_landing') }}