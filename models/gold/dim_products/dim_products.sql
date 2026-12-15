SELECT 
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm
FROM {{ ref("stg_olist_products_dataset") }}