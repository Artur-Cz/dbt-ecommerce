WITH  bronze_export AS (
    SELECT 
        seller_id,
        seller_zip_code_prefix,
        seller_city,
        seller_state
    FROM {{ source("olist_bronze", "olist_sellers_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(seller_id), '') AS seller_id,
        CAST(seller_zip_code_prefix AS int) AS seller_zip_code_prefix,
        LOWER(NULLIF(TRIM(regexp_replace(customer_city, '\\s+', ' '), ''))) AS seller_city,
        UPPER(NULLIF(TRIM(regexp_replace(customer_state, '\\s+', ' '), ''))) AS seller_state
    FROM bronze_export
),

standardized_data AS (
    SELECT
        seller_id,
        COALESCE(seller_zip_code_prefix, -1) AS seller_zip_code_prefix,
        COALESCE(seller_city, 'n/a') AS seller_city,
        COALESCE(seller_city, 'N/A') AS seller_state
    FROM cleaned_data
),

deduplicated_data AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY seller_id ORDER BY seller_id) AS duplicate_count
    FROM standardized_data
)

SELECT
    seller_id AS sel_seller_id,
    seller_zip_code_prefix AS sel_seller_zip_code_prefix,
    seller_city AS sel_seller_city,
    seller_state AS sel_seller_state
FROM cleaned_data
WHERE duplicate_count = 1