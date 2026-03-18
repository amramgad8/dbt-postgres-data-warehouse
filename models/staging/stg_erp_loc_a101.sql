{{ config(materialized='view') }}

WITH source AS (
    SELECT * FROM {{ source('bronze_layer', 'erp_loc_a101') }}
),

renamed AS (
    SELECT
        TRIM("CID")                     AS customer_id,
        TRIM("CNTRY")                   AS country_code,
        'ERP'                           AS dw_source_system,
        CURRENT_TIMESTAMP               AS dw_inserted_at
    FROM source
)

SELECT * FROM renamed
