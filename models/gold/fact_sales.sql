{# 
    Model Configuration:
    - Materialize the model as an incremental table.
    - unique_key: Uses a composite key to prevent data loss.
    - pre_hook: Calls a custom macro to create the partitioned parent table.
    - indexes: B-Tree indexes created on the most frequently filtered columns.
#}
{{
    config(
        materialized = 'incremental',
        unique_key   = 'sales_key',
        pre_hook     = "{{ create_partitioned_fact_sales(this) }}",
        indexes = [
            {'columns': ['order_date'],   'type': 'btree'},
            {'columns': ['customer_key'], 'type': 'btree'},
            {'columns': ['product_key'],  'type': 'btree'}
        ]
    )
}}

/*
    Gold Layer: fact_sales
    - Purpose: Acts as the central fact table for the Star Schema.
    - Role: Joins dimension records (products, customers) to the transaction data.
    - Resolves surrogate keys from dim_products and dim_customers.
    - Grain: One row per sales order line (representing individual items in a single transaction).
*/

WITH sales AS (
    -- Fetch data from the Silver layer sales table which is already cleansed and standardized.
    SELECT * FROM {{ ref('slv_crm_sales_details') }}
    
    -- Core change: Filter new data only (handles empty table scenarios).
    -- Removed the 's.' alias because it doesn't exist in this CTE scope.
    {% if is_incremental() %}
        WHERE dw_inserted_at >= (SELECT COALESCE(MAX(dw_inserted_at), '1900-01-01'::TIMESTAMP) FROM {{ this }})
    {% endif %}
),

products AS (
    SELECT * FROM {{ ref('dim_products') }}
),

customers AS (
    SELECT * FROM {{ ref('dim_customers') }}
),

fact AS (
    SELECT
        -- Core change: Create a unique surrogate key using source data.
        MD5(CONCAT(s.order_number::TEXT, '_', s.product_key::TEXT)) AS sales_key,
        
        -- Transactional Details
        s.order_number,
        
        -- Surrogate Keys from Dimensions
        p.product_key,
        c.customer_key,
        
        -- Dates
        s.order_date,
        s.ship_date,
        s.due_date,
        
        -- Facts / Measures
        s.sales_amount,
        s.quantity,
        s.unit_price,

        -- 🚨 CRITICAL ADDITION: Must be included so the incremental macro can find it next time!
        s.dw_inserted_at
        
    FROM sales s
    -- 🚨 FIXED JOIN: Strip the prefix from sales.product_key to match dim_products.product_number
    LEFT JOIN products p
        ON SUBSTRING(s.product_key, 7, LENGTH(s.product_key)) = p.product_number
    LEFT JOIN customers c
        ON s.customer_id = c.customer_id
)

SELECT * FROM fact