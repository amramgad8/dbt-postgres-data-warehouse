{{ config(materialized='view') }}

SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price,
    'CRM'                   AS dw_source_system,
    CURRENT_TIMESTAMP       AS dw_inserted_at
FROM {{ source('bronze_layer', 'crm_sales_details') }}
