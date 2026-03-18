{{ config(materialized='table') }}

/*
    Silver: ERP Location Data (LOC_A101)
    - Remove dashes from customer_id to align with CRM customer_number format
    - Map country codes to full country names
*/

WITH source AS (
    SELECT * FROM {{ ref('stg_erp_loc_a101') }}
),

cleaned AS (
    SELECT
        -- Remove dashes to align with CRM customer_number join key
        REPLACE(customer_id, '-', '')                   AS customer_id,

        CASE
            WHEN TRIM(country_code) = 'DE'              THEN 'Germany'
            WHEN TRIM(country_code) IN ('US', 'USA')    THEN 'United States'
            WHEN TRIM(country_code) = ''
              OR country_code IS NULL                   THEN 'n/a'
            ELSE TRIM(country_code)
        END                                             AS country,

        dw_source_system,
        dw_inserted_at,
        '{{ invocation_id }}'                           AS dbt_invocation_id
    FROM source
)

SELECT * FROM cleaned
