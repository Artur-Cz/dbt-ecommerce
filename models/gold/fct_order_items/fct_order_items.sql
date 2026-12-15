WITH orders AS (
    SELECT
        order_id,
        customer_id,
        order_purchase_timestamp,
        order_status
    FROM {{ ref('stg_olist_orders_dataset') }}
),

products AS (
    SELECT
    product_id,
        product_category_name,
        product_weight_g
    FROM {{ ref('stg_olist_products_dataset') }}
),

sellers AS (
    SELECT
        seller_id,
        seller_city,
        seller_state
    FROM {{ ref('stg_olist_sellers_dataset') }}
)



SELECT
    o.order_id,
    oi.order_item_id,
    o.customer_id,
    o.order_purchase_timestamp,
    o.order_status,
    p.product_id,
    p.product_category_name,
    p.product_weight_g,
    s.seller_id,
    s.seller_city,
    s.seller_state,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    oi.shipping_limit_date
FROM {{ ref("stg_olist_order_items_dataset") }} AS oi
LEFT JOIN orders AS o
    ON oi.order_id = o.order_id
LEFT JOIN products as p
    ON oi.product_id = p.product_id
LEFT JOIN sellers AS s
    ON oi.seller_id = s.seller_id