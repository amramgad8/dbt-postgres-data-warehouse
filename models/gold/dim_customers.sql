{{ config(materialized='table') }}

/*
    Gold: dim_customers
    - Integrated from slv_crm_cust_info + slv_erp_cust_az12 + slv_erp_loc_a101
    - CRM is the primary source for gender; fallback to ERP when CRM reports 'n/a'
    - Surrogate key generated via MD5(customer_number + customer_id) for absolute uniqueness
*/

WITH crm_customers AS (
    SELECT * FROM {{ ref('slv_crm_cust_info') }}
),

erp_demographics AS (
    SELECT * FROM {{ ref('slv_erp_cust_az12') }}
),

erp_locations AS (
    SELECT * FROM {{ ref('slv_erp_loc_a101') }}
),

integrated AS (
    SELECT
        -- 👈 التعديل هنا: دمج رقم العميل مع الـ ID الأصلي لضمان تفرد الصف 100%
        MD5(CONCAT(c.customer_number::TEXT, '_', c.customer_id::TEXT)) AS customer_key, 
        
        c.customer_id,
        c.customer_number,
        c.first_name,
        c.last_name,
        COALESCE(l.country, 'n/a')                  AS country,
        c.marital_status,
        -- CRM is authoritative for gender; fall back to ERP if CRM reports n/a
        CASE
            WHEN c.gender != 'n/a' THEN c.gender
            ELSE COALESCE(d.gender, 'n/a')
        END                                         AS gender,
        d.birth_date,
        c.create_date
    FROM crm_customers c
    LEFT JOIN erp_demographics d
        ON c.customer_number = d.customer_id
    LEFT JOIN erp_locations l
        ON c.customer_number = l.customer_id
)

SELECT * FROM integrated