WITH  bronze_export AS (
    SELECT 
        review_id,
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    FROM {{ source("olist_bronze", "olist_order_reviews_dataset") }}
),

cleaned_data AS (
    SELECT
        NULLIF(TRIM(review_id), '') AS review_id,
        NULLIF(TRIM(order_id), '') AS order_id,
        CAST(review_score AS int) AS review_score,
        NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
        NULLIF(TRIM(review_comment_message), '') AS review_comment_message,
        CAST(review_creation_date AS DATE) AS review_creation_date,
        CAST(review_answer_timestamp AS DATE) AS review_answer_timestamp
    FROM bronze_export
    WHERE review_creation_date IS NOT NULL
),

standardized_data AS (
    SELECT
        review_id,
        COALESCE(order_id, 'NULL') AS order_id,
        COALESCE(review_score, -1) AS review_score,
        COALESCE(review_comment_title, 'N/A') AS review_comment_title,
        COALESCE(review_comment_message, 'N/A') AS review_comment_message,
        COALESCE(review_creation_date, '1900-01-01') AS review_creation_date,
        COALESCE(review_answer_timestamp, '1900-01-01') AS review_answer_timestamp
    FROM cleaned_data
    WHERE review_id IS NOT NULL
),

deduplicated_data AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY review_id ORDER BY review_id) AS duplicate_count
    FROM standardized_data
)

SELECT
    review_id AS review_id,
    order_id AS order_id,
    review_score AS review_score,
    review_comment_title AS review_comment_title,
    review_comment_message AS review_comment_message,
    review_creation_date AS review_creation_date,
    review_answer_timestamp AS review_answer_timestamp
FROM deduplicated_data
WHERE duplicate_count = 1