{{ config(materialized='view') }}

SELECT
    prd_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt,
    'CRM'                   AS dw_source_system,
    CURRENT_TIMESTAMP       AS dw_inserted_at
FROM {{ source('bronze_layer', 'crm_prd_info') }}
