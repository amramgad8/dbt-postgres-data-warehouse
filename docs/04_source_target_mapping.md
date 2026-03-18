# 04_Source_to_Target_Mapping.md

## Source → Warehouse Mapping

---

# Customer Dimension Mapping

| Source        | Column             | Target         |
| ------------- | ------------------ | -------------- |
| CRM cust_info | cst_id             | customer_id    |
| CRM cust_info | cst_firstname      | first_name     |
| CRM cust_info | cst_lastname       | last_name      |
| CRM cust_info | cst_marital_status | marital_status |
| CRM cust_info | cst_gndr           | gender         |
| ERP CUST_AZ12 | BDATE              | birth_date     |
| ERP LOC_A101  | CNTRY              | country        |

---

# Product Dimension Mapping

| Source          | Column   | Target       |
| --------------- | -------- | ------------ |
| CRM prd_info    | prd_id   | product_id   |
| CRM prd_info    | prd_nm   | product_name |
| CRM prd_info    | prd_cost | cost         |
| ERP PX_CAT_G1V2 | CAT      | category     |
| ERP PX_CAT_G1V2 | SUBCAT   | subcategory  |

---

# Sales Fact Mapping

| Source            | Column       | Target       |
| ----------------- | ------------ | ------------ |
| CRM sales_details | sls_ord_num  | order_number |
| CRM sales_details | sls_cust_id  | customer_key |
| CRM sales_details | sls_prd_key  | product_key  |
| CRM sales_details | sls_sales    | sales_amount |
| CRM sales_details | sls_quantity | quantity     |
| CRM sales_details | sls_price    | unit_price   |

---

# Recommended Repository Structure

```
data_warehouse_project/

docs/
01_business_prd.md
02_technical_design.md
03_data_catalog.md
04_source_target_mapping.md

models/
bronze/
staging/
silver/
gold/

snapshots/
macros/
tests/
```

---

# Final Advice

Your **project is now structured like a real enterprise data platform project**.

Most portfolios only show code.

This shows:

* architecture
* governance
* documentation
* modeling
* transformation
* lineage

Which is exactly what **senior data engineers and architects do**.

---

If you want, the **next step that will massively upgrade your project** is building a **complete Star Schema design diagram + ERD for your Gold layer**, which is usually the most impressive thing in a data engineering portfolio.