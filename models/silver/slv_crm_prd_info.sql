{{ config(materialized='table') }}

/*
    Silver: CRM Product Info
    - Extract category ID from the product_key prefix
    - Derive prd_end_dt using LEAD() window function (one day before next effective date)
    - Map product line codes to descriptive names
*/

WITH source AS (
    SELECT * FROM {{ ref('stg_crm_prd_info') }}
),

transformed AS (
    SELECT
        product_id,
        -- Extract category ID: first 5 chars of product_key, replace '-' with '_'
        REPLACE(SUBSTRING(product_key, 1, 5), '-', '_')    AS cat_id,
        -- Extract actual product number: everything after the 7th character
        SUBSTRING(product_key, 7, LENGTH(product_key))     AS product_number,
        product_name,
        product_cost,
        CASE
            WHEN UPPER(product_line_code) = 'M' THEN 'Mountain'
            WHEN UPPER(product_line_code) = 'R' THEN 'Road'
            WHEN UPPER(product_line_code) = 'S' THEN 'Other Sales'
            WHEN UPPER(product_line_code) = 'T' THEN 'Touring'
            ELSE 'n/a'
        END                                                 AS product_line,
        start_date,
        -- Derive end_date as one day before the next effective start_date for that product number
        CAST(
            LEAD(start_date) OVER (
                PARTITION BY SUBSTRING(product_key, 7, LENGTH(product_key))
                ORDER BY start_date
            ) - INTERVAL '1 day'
            AS DATE
        )                                                   AS end_date,
        dw_source_system,
        dw_inserted_at,
        '{{ invocation_id }}'                               AS dbt_invocation_id
    FROM source
)

SELECT * FROM transformed
