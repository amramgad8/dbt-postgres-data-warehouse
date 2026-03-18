{{ config(materialized='view') }}

WITH source AS (
    SELECT * FROM {{ source('bronze_layer', 'erp_cust_az12') }}
),

renamed AS (
    SELECT
        TRIM("CID")                     AS customer_id,
        "BDATE"::DATE                   AS birth_date,
        TRIM("GEN")                     AS gender_code,
        'ERP'                           AS dw_source_system,
        CURRENT_TIMESTAMP               AS dw_inserted_at
    FROM source
)

SELECT * FROM renamed
