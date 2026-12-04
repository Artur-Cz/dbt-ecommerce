WITH  bronze_export AS (
    SELECT 
        order_id,
        order_item_id,
        product_id,
        seller_id,
        shipping_limit_date,
        price,
        freight_value
    FROM {{ source("olist_bronze", "olist_order_items_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(order_id), '') AS order_id,
        CAST(order_item_id AS int) AS order_item_id,
        NULLIF(TRIM(product_id), '') AS product_id,
        NULLIF(TRIM(seller_id), '') AS seller_id,
        CAST(shipping_limit_date AS DATE) AS shipping_limit_date,
        CAST(price AS DECIMAL(12, 2)) AS price,
        CAST(freight_value AS DECIMAL(12, 2)) AS freight_value
    FROM bronze_export
),

standardized_data AS (
    SELECT
        order_id, 
        COALESCE(order_item_id, -1) AS order_item_id
        product_id,
        seller_id,
        COALESCE(shipping_limit_date, '1900-01-01') AS shipping_limit_date,
        COALESCE(price, -1.00) AS price,
        COALESCE(freight_value, -1.00) AS freight_value
    FROM cleaned_data
)

SELECT
    order_id AS ori_order_id,
    order_item_id AS ori_order_item_id,
    product_id AS ori_product_id,
    seller_id AS ori_seller_id,
    shipping_limit_date AS ori_shipping_limit_date,
    price AS ori_price,
    freight_value AS ori_freight_value
FROM standardized_data