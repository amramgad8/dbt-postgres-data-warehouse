{{ config(materialized='view') }}

WITH source AS (
    SELECT * FROM {{ source('bronze_layer', 'crm_prd_info') }}
),

renamed AS (
    SELECT
        prd_id                          AS product_id,
        TRIM(prd_key)                   AS product_key,
        TRIM(prd_nm)                    AS product_name,
        COALESCE(prd_cost, 0)::NUMERIC  AS product_cost,
        TRIM(prd_line)                  AS product_line_code,
        NULLIF(TRIM(prd_start_dt), '')::DATE AS start_date,
        NULLIF(TRIM(prd_end_dt), '')::DATE   AS end_date,
        'CRM'                           AS dw_source_system,
        CURRENT_TIMESTAMP               AS dw_inserted_at
    FROM source
)

SELECT * FROM renamed
