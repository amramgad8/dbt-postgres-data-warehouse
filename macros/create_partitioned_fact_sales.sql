{% macro create_partitioned_fact_sales(relation) %}
    {#
        Macro: create_partitioned_fact_sales
        Purpose:
            Creates or refreshes the partitioned parent table for fact_sales using
            PostgreSQL declarative RANGE partitioning on the `order_date` column.

        Strategy:
            - Drops and recreates the parent table when --full-refresh is passed.
            - Creates year-level child partitions for a rolling window (2020-2027).
            - Creates a DEFAULT partition to catch any out-of-range dates.
            - On subsequent incremental runs the structure already exists, so this
              is a no-op (the IF NOT EXISTS guards prevent re-creation).

        Usage (in model config):
            pre_hook = "{{ create_partitioned_fact_sales(this) }}"
    #}

    {%- set target_schema = relation.schema -%}
    {%- set target_table  = relation.identifier -%}

    {#-- On full-refresh, drop the entire partitioned hierarchy before rebuilding --#}
    {% if flags.FULL_REFRESH %}
        DROP TABLE IF EXISTS {{ relation }} CASCADE;
    {% endif %}

    {#-- Create the partitioned parent table (no-op if it already exists) --#}
    CREATE TABLE IF NOT EXISTS {{ relation }} (
        sales_key     VARCHAR,    
        order_number  VARCHAR,
        product_key   VARCHAR,
        customer_key  VARCHAR,
        order_date    DATE,
        ship_date     DATE,
        due_date      DATE,
        sales_amount  NUMERIC,
        quantity      INTEGER,
        unit_price    NUMERIC,
        dw_inserted_at TIMESTAMP
    ) PARTITION BY RANGE (order_date);

    {#-- Create year-level child partitions --#}
    {% set start_year = 2020 %}
    {% set end_year   = 2027 %}

    {% for year in range(start_year, end_year + 1) %}
        CREATE TABLE IF NOT EXISTS {{ target_schema }}.{{ target_table }}_{{ year }}
            PARTITION OF {{ relation }}
            FOR VALUES FROM ('{{ year }}-01-01') TO ('{{ year + 1 }}-01-01');
    {% endfor %}

    {#-- Default partition catches any dates outside the defined range --#}
    CREATE TABLE IF NOT EXISTS {{ target_schema }}.{{ target_table }}_default
        PARTITION OF {{ relation }}
        DEFAULT;

{% endmacro %}
