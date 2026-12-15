WITH reviews AS (
    SELECT
        order_id,
        AVG(review_score) AS avg_review_score,
        COUNT(*) AS review_count
    FROM {{ ref('stg_olist_order_reviews_dataset') }}
    GROUP BY order_id
),

order_items AS(
    SELECT
        order_id,
        COUNT(*) AS total_items,
        SUM(price) AS total_price,
        SUM(freight_value) AS total_freight_value
    FROM {{ ref('stg_olist_order_items_dataset') }}
    GROUP BY order_id
),

payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value,
        COUNT(payment_sequential) AS payment_count
    FROM {{ ref('stg_olist_order_payments_dataset') }}
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    oi.total_items,
    oi.total_price,
    oi.total_freight_value,
    p.total_payment_value,
    p.payment_count,
    COALESCE(r.avg_review_score, 0) AS average_review_score,
    COALESCE(r.review_count, 0) AS review_count
FROM {{ ref("stg_olist_orders_dataset") }} AS o
LEFT JOIN reviews AS r
    ON o.order_id = r.order_id
LEFT JOIN order_items AS oi
    ON o.order_id = oi.order_id
LEFT JOIN payments AS p
    ON o.order_id = p.order_id
    