WITH bronze_export AS (
    SELECT 
        product_category_name,
        product_category_name_english
    FROM {{ source("olist_bronze", "product_category_name_translation") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(product_category_name), '') AS product_category_name,
        NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english
    FROM bronze_export
),

standardized_data AS (
    SELECT
        COALESCE(product_category_name, 'N/A') AS product_category_name,
        COALESCE(product_category_name_english, 'N/A') AS product_category_name_english
    FROM cleaned_data
    WHERE product_category_name IS NOT NULL
)

SELECT
    product_category_name AS product_category_name,
    product_category_name_english AS product_category_name_english
FROM standardized_data