{{ config(materialized='view') }}

SELECT
    "ID"                    AS id,
    "CAT"                   AS cat,
    "SUBCAT"                AS subcat,
    "MAINTENANCE"           AS maintenance,
    'ERP'                   AS dw_source_system,
    CURRENT_TIMESTAMP       AS dw_inserted_at
FROM {{ source('bronze_layer', 'erp_px_cat_g1v2') }}
