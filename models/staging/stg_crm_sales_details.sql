{{ config(materialized='view') }}

WITH source AS (
    SELECT * FROM {{ source('bronze_layer', 'crm_sales_details') }}
),

renamed AS (
    SELECT
        TRIM(sls_ord_num)               AS order_number,
        TRIM(sls_prd_key)               AS product_key,
        sls_cust_id                     AS customer_id,
        sls_order_dt                    AS order_date_int,
        sls_ship_dt                     AS ship_date_int,
        sls_due_dt                      AS due_date_int,
        sls_sales                       AS sales_amount,
        sls_quantity                    AS quantity,
        sls_price                       AS unit_price,
        'CRM'                           AS dw_source_system,
        CURRENT_TIMESTAMP               AS dw_inserted_at
    FROM source
)

SELECT * FROM renamed
