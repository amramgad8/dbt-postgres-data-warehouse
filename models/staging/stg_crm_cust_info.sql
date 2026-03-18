{{ config(materialized='view') }}

WITH source AS (
    SELECT * FROM {{ source('bronze_layer', 'crm_cust_info') }}
),

renamed AS (
    SELECT
        cst_id                          AS customer_id,
        TRIM(cst_key)                   AS customer_number,
        TRIM(cst_firstname)             AS first_name,
        TRIM(cst_lastname)              AS last_name,
        TRIM(cst_marital_status)        AS marital_status_code,
        TRIM(cst_gndr)                  AS gender_code,
        cst_create_date::DATE           AS create_date,
        'CRM'                           AS dw_source_system,
        CURRENT_TIMESTAMP               AS dw_inserted_at
    FROM source
    WHERE cst_id IS NOT NULL
)

SELECT * FROM renamed
