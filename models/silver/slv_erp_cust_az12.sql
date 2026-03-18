{{ config(materialized='table') }}

/*
    Silver: ERP Customer Demographics (CUST_AZ12)
    - Strip 'NAS' prefix from customer_id
    - Null out future birth dates (data quality fix)
    - Normalize gender codes to descriptive values
*/

WITH source AS (
    SELECT * FROM {{ ref('stg_erp_cust_az12') }}
),

cleaned AS (
    SELECT
        -- Remove 'NAS' prefix if present in the customer_id
        CASE
            WHEN customer_id LIKE 'NAS%'
                THEN SUBSTRING(customer_id, 4, LENGTH(customer_id))
            ELSE customer_id
        END                                             AS customer_id,

        -- Set future birth dates to NULL (invalid data)
        CASE
            WHEN birth_date > CURRENT_DATE THEN NULL
            ELSE birth_date
        END                                             AS birth_date,

        CASE
            WHEN UPPER(TRIM(gender_code)) IN ('F', 'FEMALE') THEN 'Female'
            WHEN UPPER(TRIM(gender_code)) IN ('M', 'MALE')   THEN 'Male'
            ELSE 'n/a'
        END                                             AS gender,

        dw_source_system,
        dw_inserted_at,
        '{{ invocation_id }}'                           AS dbt_invocation_id
    FROM source
)

SELECT * FROM cleaned
