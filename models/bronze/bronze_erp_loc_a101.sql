{{ config(materialized='view') }}

SELECT
    "CID"                   AS cid,
    "CNTRY"                 AS cntry,
    'ERP'                   AS dw_source_system,
    CURRENT_TIMESTAMP       AS dw_inserted_at
FROM {{ source('bronze_layer', 'erp_loc_a101') }}
