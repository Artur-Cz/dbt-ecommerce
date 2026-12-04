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
        LOWER(NULLIF(TRIM(regexp_replace(seller_city, '\\s+', ' ')), '')) AS seller_city,
        UPPER(NULLIF(TRIM(regexp_replace(seller_state, '\\s+', ' ')), '')) AS seller_state
    FROM bronze_export
),

standardized_data AS (
    SELECT
        seller_id,
        COALESCE(seller_zip_code_prefix, -1) AS seller_zip_code_prefix,
        COALESCE(seller_city, 'n/a') AS seller_city,
        COALESCE(seller_state, 'N/A') AS seller_state
    FROM cleaned_data
    WHERE seller_id IS NOT NULL
),

deduplicated_data AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY seller_id ORDER BY seller_id) AS duplicate_count
    FROM standardized_data
)

SELECT
    seller_id AS seller_id,
    seller_zip_code_prefix AS seller_zip_code_prefix,
    seller_city AS seller_city,
    seller_state AS seller_state
FROM deduplicated_data
WHERE duplicate_count = 1