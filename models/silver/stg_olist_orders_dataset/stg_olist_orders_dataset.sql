WITH  bronze_export AS (
    SELECT 
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp,
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date
    FROM {{ source("olist_bronze", "olist_orders_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(order_id), '') AS order_id,
        NULLIF(TRIM(customer_id), '') AS customer_id,
        NULLIF(TRIM(order_status), '') AS order_status,
        order_purchase_timestamp,
        order_approved_at,
        CAST(order_delivered_carrier_date AS DATE) AS order_delivered_carrier_date,
        CAST(order_delivered_customer_date AS DATE) AS order_delivered_customer_date
    FROM bronze_export
),

standardized_data AS (
    SELECT
        order_id,
        COALESCE(customer_id, 'NULL') AS customer_id,
        COALESCE(order_status, 'N/A') AS order_status,
        COALESCE(order_purchase_timestamp, TIMESTAMP '1900-01-01 00:00:00') AS order_purchase_timestamp
        COALESCE(order_approved_at, TIMESTAMP '1900-01-01 00:00:00') AS order_approved_at
        COALESCE(order_delivered_carrier_date, '1900-01-01') AS order_delivered_carrier_date,
        COALESCE(order_delivered_customer_date, '1900-01-01') AS order_delivered_customer_date
    FROM cleaned_data
    WHERE order_id IS NOT NULL
),

deduplicated_data AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_id) AS duplicate_count
    FROM standardized_data
)

SELECT
    order_id AS order_id,
    customer_id AS customer_id,
    order_status AS order_status,
    order_purchase_timestamp AS order_purchase_timestamp,
    order_approved_at AS order_approved_at,
    order_delivered_carrier_date AS order_delivered_carrier_date,
    order_delivered_customer_date AS order_delivered_customer_date
FROM deduplicated_data
WHERE duplicate_count = 1