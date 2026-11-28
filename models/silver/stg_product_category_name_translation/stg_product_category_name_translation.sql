SELECT 
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM {{ source("olist_bronze", "product_category_name_translation") }}