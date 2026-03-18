-- assert_positive_sales.sql
-- Custom singular test: validates that all sales_amount values in fact_sales are positive.
-- A non-empty result means the test fails.

SELECT
    order_number,
    sales_amount,
    quantity,
    unit_price
FROM {{ ref('fact_sales') }}
WHERE sales_amount IS NULL
   OR sales_amount <= 0
