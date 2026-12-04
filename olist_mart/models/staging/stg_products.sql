-- Staging model: typed products with English category.
-- Grain: 1 row per product.
with typed as (
    select
        product_id,
        product_category_name as category_portuguese,
        try_cast(product_name_lenght as int)        as name_length_chars,
        try_cast(product_description_lenght as int) as description_length_chars,
        try_cast(product_photos_qty as int)         as photos_qty,
        try_cast(product_weight_g as int)           as weight_g,
        try_cast(product_length_cm as int)          as length_cm,
        try_cast(product_height_cm as int)          as height_cm,
        try_cast(product_width_cm as int)           as width_cm
    from {{ source('olist_raw', 'products_landing') }}
)
select
    t.*,
    tr.category_english
from typed t
left join {{ ref('stg_category_translation') }} tr
    on t.category_portuguese = tr.category_portuguese