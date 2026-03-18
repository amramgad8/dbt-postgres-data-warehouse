{% snapshot snp_crm_prd_info %}

{{
    config(
        target_schema='snapshots',
        unique_key='product_id',
        strategy='check',
        check_cols=['product_name', 'product_cost', 'product_line_code', 'start_date', 'end_date'],
        invalidate_hard_deletes=True
    )
}}

SELECT
    product_id,
    product_key,
    product_name,
    product_cost,
    product_line_code,
    start_date,
    end_date,
    dw_source_system,
    dw_inserted_at
FROM {{ ref('stg_crm_prd_info') }}

{% endsnapshot %}
