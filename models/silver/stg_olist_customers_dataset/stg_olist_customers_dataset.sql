WITH  bronze_export AS (
    SELECT 
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix,
        customer_city,
        customer_state
    FROM {{ source("olist_bronze", "olist_customers_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(customer_id), '') AS customer_id,
        NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
        CAST(customer_zip_code_prefix AS int) AS customer_zip_code_prefix,
        LOWER(NULLIF(TRIM(regexp_replace(customer_city, '\\s+', ' '), ''))) AS customer_city,
        UPPER(NULLIF(TRIM(regexp_replace(customer_state, '\\s+', ' '), ''))) AS customer_state
    FROM bronze_export
),

standardized_data AS (
    SELECT
        customer_id,
        customer_unique_id,
        COALESCE(customer_zip_code_prefix, -1) AS customer_zip_code_prefix,
        COALESCE(customer_city, 'n/a') AS customer_city,
        COALESCE(customer_state, 'N/A') AS customer_state
    FROM cleaned_data
    WHERE customer_id IS NOT NULL AND customer_unique_id IS NOT NULL
),

deduplicated_data AS (
    SELECT
        *,
        row_number() OVER (PARTITION BY customer_id ORDER BY customer_id) AS duplicate_count
    FROM standardized_data
)

SELECT
    customer_id AS cus_customer_id,
    customer_unique_id AS cus_customer_unique_id,
    customer_zip_code_prefix AS cus_customer_zip_code_prefix,
    customer_city AS cus_customer_city,
    customer_state AS cus_customer_state
FROM deduplicated_data
WHERE duplicate_count = 1