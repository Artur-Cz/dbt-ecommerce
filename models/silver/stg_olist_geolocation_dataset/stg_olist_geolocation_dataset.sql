WITH  bronze_export AS (
    SELECT 
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    FROM {{ source("olist_bronze", "olist_geolocation_dataset") }}
),

cleaned_data AS (
    SELECT
        CAST(geolocation_zip_code_prefix AS int) AS geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        LOWER(NULLIF(TRIM(regexp_replace(geolocation_city, '\\s+', ' ')), '')) AS geolocation_city,
        UPPER(NULLIF(TRIM(regexp_replace(geolocation_state, '\\s+', ' ')), '')) AS geolocation_state
    FROM bronze_export
),

standardized_data AS (
    SELECT
        COALESCE(geolocation_zip_code_prefix, -1) AS geolocation_zip_code_prefix,
        COALESCE(geolocation_lat, -1) AS geolocation_lat,
        COALESCE(geolocation_lng, -1) AS geolocation_lng,
        COALESCE(geolocation_city, 'n/a') AS geolocation_city,
        COALESCE(geolocation_state, 'N/A') AS geolocation_state
    FROM cleaned_data
)

SELECT
    geolocation_zip_code_prefix AS geolocation_zip_code_prefix,
    geolocation_lat AS geolocation_lat,
    geolocation_lng AS geolocation_lng,
    geolocation_city AS geolocation_city,
    geolocation_state AS geolocation_state
FROM standardized_data