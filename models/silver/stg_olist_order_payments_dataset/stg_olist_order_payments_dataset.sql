SELECT 
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM {{ source("olist_bronze", "olist_order_payments_dataset") }}