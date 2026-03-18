{{ config(materialized='view') }}

SELECT
    "CID"                   AS cid,
    "BDATE"                 AS bdate,
    "GEN"                   AS gen,
    'ERP'                   AS dw_source_system,
    CURRENT_TIMESTAMP       AS dw_inserted_at
FROM {{ source('bronze_layer', 'erp_cust_az12') }}
