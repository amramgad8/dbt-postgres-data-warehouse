{{ config(materialized='view') }}

SELECT
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date,
    'CRM'                   AS dw_source_system,
    CURRENT_TIMESTAMP       AS dw_inserted_at
FROM {{ source('bronze_layer', 'crm_cust_info') }}
