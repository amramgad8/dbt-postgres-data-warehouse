{% snapshot snp_crm_cust_info %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='check',
        check_cols=['first_name', 'last_name', 'marital_status_code', 'gender_code'],
        invalidate_hard_deletes=True
    )
}}

SELECT
    customer_id,
    customer_number,
    first_name,
    last_name,
    marital_status_code,
    gender_code,
    create_date,
    dw_source_system,
    dw_inserted_at
FROM {{ ref('stg_crm_cust_info') }}

{% endsnapshot %}
