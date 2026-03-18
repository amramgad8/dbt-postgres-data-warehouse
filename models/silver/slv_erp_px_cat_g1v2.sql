{{ config(materialized='table') }}

/*
    Silver: ERP Product Categories (PX_CAT_G1V2)
    - Pass-through with audit columns (source is already clean)
*/

WITH source AS (
    SELECT * FROM {{ ref('stg_erp_px_cat_g1v2') }}
),

cleaned AS (
    SELECT
        category_id,
        category,
        subcategory,
        maintenance,
        dw_source_system,
        dw_inserted_at,
        '{{ invocation_id }}'           AS dbt_invocation_id
    FROM source
)

SELECT * FROM cleaned
