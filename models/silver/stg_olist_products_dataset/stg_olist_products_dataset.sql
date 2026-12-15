WITH  bronze_export AS (
    SELECT 
        product_id,
        product_category_name,
        product_name_lenght,
        product_description_lenght,
        product_photos_qty,
        product_weight_g,
        product_length_cm
    FROM {{ source("olist_bronze", "olist_products_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(product_id), '') AS product_id,
        NULLIF(TRIM(product_category_name), '') AS product_category_name,
        CAST(product_name_lenght AS int) AS product_name_lenght,
        CAST(product_description_lenght AS int) AS product_description_lenght,
        CAST(product_photos_qty AS int) AS product_photos_qty,
        CAST(product_weight_g AS int) AS product_weight_g,
        CAST(product_length_cm AS int) AS product_length_cm
    FROM bronze_export
),

standardized_data AS (
    SELECT
        product_id,
        COALESCE(product_category_name, 'N/A') AS product_category_name,       
        COALESCE(product_name_lenght, -1) AS product_name_lenght,
        COALESCE(product_description_lenght, -1) AS product_description_lenght,
        COALESCE(product_photos_qty, -1) AS product_photos_qty,
        COALESCE(product_weight_g, -1) AS product_weight_g,
        COALESCE(product_length_cm, -1) AS product_length_cm
    FROM cleaned_data
    WHERE product_id IS NOT NULL
),

deduplicated_data AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY product_id) AS duplicate_count
    FROM standardized_data
)

SELECT
    product_id AS product_id,
    product_category_name AS product_category_name,
    product_name_lenght AS product_name_lenght,
    product_description_lenght AS product_description_lenght,
    product_photos_qty AS product_photos_qty,
    product_weight_g AS product_weight_g,
    product_length_cm AS product_length_cm
FROM deduplicated_data
WHERE duplicate_count = 1