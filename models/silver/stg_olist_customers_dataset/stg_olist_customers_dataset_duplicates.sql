WITH customer_duplicates AS (
    SELECT
        *,
        row_number() OVER (PARTITION BY customer_id ORDER BY customer_id) AS duplicate_count
    FROM {{ source("olist_bronze", "olist_customers_dataset") }}
)

SELECT *
FROM customer_duplicates
WHERE duplicate_count > 1