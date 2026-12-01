WITH  bronze_export AS (
    SELECT 
        order_id,
        payment_sequential,
        payment_type,
        payment_installments,
        payment_value
    FROM {{ source("olist_bronze", "olist_order_payments_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(order_id), '') AS order_id,
        CAST(payment_sequential AS int) AS payment_sequential,
        NULLIF(TRIM(payment_type), '') AS payment_type,
        CAST(payment_installments AS int) AS payment_installments,
        CAST(payment_value AS DECIMAL(12, 2)) AS payment_value
    FROM bronze_export
),

standardized_data AS (
    SELECT
        order_id,
        COALESCE(payment_sequential, -1) AS payment_sequential,
        COALESCE(payment_type, 'N/A') AS payment_type,
        COALESCE(payment_installments, -1) AS payment_installments,
        COALESCE(payment_value, -1.00) AS payment_value
    FROM cleaned_data
    WHERE order_id IS NOT NULL
)

SELECT
    payment_sequential AS orp_payment_sequential,
    payment_type AS orp_payment_type,
    payment_installments AS orp_payment_installments,
    payment_value AS orp_payment_value
FROM standardized_data