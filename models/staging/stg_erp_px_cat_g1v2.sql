{{ config(materialized='view') }}

WITH source AS (
    SELECT * FROM {{ source('bronze_layer', 'erp_px_cat_g1v2') }}
),

renamed AS (
    SELECT
        TRIM("ID")                      AS category_id,
        TRIM("CAT")                     AS category,
        TRIM("SUBCAT")                  AS subcategory,
        TRIM("MAINTENANCE")             AS maintenance,
        'ERP'                           AS dw_source_system,
        CURRENT_TIMESTAMP               AS dw_inserted_at
    FROM source
)

SELECT * FROM renamed
