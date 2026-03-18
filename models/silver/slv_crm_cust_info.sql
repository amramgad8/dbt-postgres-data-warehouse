{{ config(materialized='table') }}

/*
    Silver: CRM Customer Info
    - Deduplicate by customer_id, keeping the most recent record
    - Normalize gender and marital status codes to descriptive values
*/

WITH source AS (
    SELECT * FROM {{ ref('stg_crm_cust_info') }}
),

deduped AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY create_date DESC
        ) AS _row_rank
    FROM source
),

cleaned AS (
    SELECT
        customer_id,
        customer_number,
        first_name,
        last_name,
        CASE
            WHEN UPPER(marital_status_code) = 'S' THEN 'Single'
            WHEN UPPER(marital_status_code) = 'M' THEN 'Married'
            ELSE 'n/a'
        END                                 AS marital_status,
        CASE
            WHEN UPPER(gender_code) = 'F'   THEN 'Female'
            WHEN UPPER(gender_code) = 'M'   THEN 'Male'
            ELSE 'n/a'
        END                                 AS gender,
        create_date,
        dw_source_system,
        dw_inserted_at,
        '{{ invocation_id }}'               AS dbt_invocation_id
    FROM deduped
    WHERE _row_rank = 1
)

SELECT * FROM cleaned
