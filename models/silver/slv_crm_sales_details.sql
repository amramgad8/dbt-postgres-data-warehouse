{{ config(materialized='table') }}

/*
    Silver: CRM Sales Details
    - Convert integer date columns (YYYYMMDD format) to proper DATE type
    - Validate and recalculate sales_amount where missing or inconsistent
    - Derive unit_price where invalid using sales / quantity
*/

WITH source AS (
    SELECT * FROM {{ ref('stg_crm_sales_details') }}
),

cleaned AS (
    SELECT
        order_number,
        product_key,
        customer_id,

        -- Parse YYYYMMDD integer to DATE; null out invalid values
        CASE
            WHEN order_date_int = 0
              OR order_date_int IS NULL
              OR LENGTH(order_date_int::TEXT) != 8 THEN NULL
            ELSE TO_DATE(order_date_int::TEXT, 'YYYYMMDD')
        END                                         AS order_date,

        CASE
            WHEN ship_date_int = 0
              OR ship_date_int IS NULL
              OR LENGTH(ship_date_int::TEXT) != 8   THEN NULL
            ELSE TO_DATE(ship_date_int::TEXT, 'YYYYMMDD')
        END                                         AS ship_date,

        CASE
            WHEN due_date_int = 0
              OR due_date_int IS NULL
              OR LENGTH(due_date_int::TEXT) != 8    THEN NULL
            ELSE TO_DATE(due_date_int::TEXT, 'YYYYMMDD')
        END                                         AS due_date,

        -- Recalculate sales_amount if original is missing, zero, or inconsistent
        CASE
            WHEN sales_amount IS NULL
              OR sales_amount <= 0
              OR sales_amount != quantity * ABS(unit_price)
                THEN quantity * ABS(unit_price)
            ELSE sales_amount
        END                                         AS sales_amount,

        quantity,

        -- Derive unit_price if original is invalid
        CASE
            WHEN unit_price IS NULL OR unit_price <= 0
                THEN sales_amount / NULLIF(quantity, 0)
            ELSE unit_price
        END                                         AS unit_price,

        dw_source_system,
        dw_inserted_at,
        '{{ invocation_id }}'                       AS dbt_invocation_id
    FROM source
)

SELECT * FROM cleaned
