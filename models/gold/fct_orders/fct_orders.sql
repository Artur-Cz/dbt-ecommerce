WITH reviews AS (

    SELECT
        order_id,
        AVG(review_score) AS avg_review_score,
        COUNT(*) AS review_count

    FROM {{ ref('stg_olist_order_reviews_dataset') }}
    GROUP BY order_id
)

SELECT
    ord_order_id,
    ord_customer_id,
    ord_order_status,
    ord_order_purchase_time,
    ord_order_approved_at,
    ord_order_delivered_carrier_date,
    ord_order_delivered_customer_date,
    r.avg_review_score
FROM {{ ref("stg_olist_orders_dataset") }} AS o
LEFT JOIN reviews AS r
ON o.ord_order_id = r.orr_order_id