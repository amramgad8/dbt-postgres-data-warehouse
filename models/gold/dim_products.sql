{{ config(materialized='table') }}

/*
    Gold: dim_products
    - Integrated from slv_crm_prd_info + slv_erp_px_cat_g1v2
    - Filters to current products only (end_date IS NULL)
    - Surrogate key generated via MD5(product_number + product_id) for absolute uniqueness
*/

WITH crm_products AS (
    SELECT * FROM {{ ref('slv_crm_prd_info') }}
),

erp_categories AS (
    SELECT * FROM {{ ref('slv_erp_px_cat_g1v2') }}
),

integrated AS (
    SELECT
        
        MD5(CONCAT(p.product_number::TEXT, '_', p.product_id::TEXT)) AS product_key,     
        
        p.product_id,
        p.product_number,
        p.product_name,
        p.cat_id                                    AS category_id,
        c.category,
        c.subcategory,
        c.maintenance,
        p.product_cost                              AS cost,
        p.product_line,
        p.start_date
    FROM crm_products p
    LEFT JOIN erp_categories c
        ON p.cat_id = c.category_id
    WHERE p.end_date IS NULL   -- Current products only; historical versions excluded
)

SELECT * FROM integrated