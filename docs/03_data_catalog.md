# 03_Source_Data_Catalog_CRM_ERP.md

## Source Data Catalog

---

# CRM Tables

## cust_info

| Column             | Type    | Description                |
| ------------------ | ------- | -------------------------- |
| cst_id             | INT     | Unique customer identifier |
| cst_key            | VARCHAR | Business customer key      |
| cst_firstname      | VARCHAR | Customer first name        |
| cst_lastname       | VARCHAR | Customer last name         |
| cst_marital_status | CHAR    | Marital status code        |
| cst_gndr           | CHAR    | Gender code                |
| cst_create_date    | DATE    | Record creation date       |

---

## prd_info

| Column       | Type    | Description          |
| ------------ | ------- | -------------------- |
| prd_id       | INT     | Product identifier   |
| prd_key      | VARCHAR | Product business key |
| prd_nm       | VARCHAR | Product name         |
| prd_cost     | DECIMAL | Product cost         |
| prd_line     | CHAR    | Product line         |
| prd_start_dt | DATE    | Product start date   |
| prd_end_dt   | DATE    | Product end date     |

---

## sales_details

| Column       | Type    | Description   |
| ------------ | ------- | ------------- |
| sls_ord_num  | VARCHAR | Order number  |
| sls_prd_key  | VARCHAR | Product key   |
| sls_cust_id  | INT     | Customer ID   |
| sls_order_dt | INT     | Order date    |
| sls_ship_dt  | INT     | Shipping date |
| sls_due_dt   | INT     | Due date      |
| sls_sales    | DECIMAL | Sales value   |
| sls_quantity | INT     | Quantity      |
| sls_price    | DECIMAL | Unit price    |

---

# ERP Tables

## CUST_AZ12

| Column | Type    | Description         |
| ------ | ------- | ------------------- |
| CID    | VARCHAR | Customer identifier |
| BDATE  | DATE    | Birth date          |
| GEN    | VARCHAR | Gender              |

---

## LOC_A101

| Column | Type    | Description         |
| ------ | ------- | ------------------- |
| CID    | VARCHAR | Customer identifier |
| CNTRY  | VARCHAR | Country             |

---

## PX_CAT_G1V2

| Column      | Type    | Description         |
| ----------- | ------- | ------------------- |
| ID          | VARCHAR | Product identifier  |
| CAT         | VARCHAR | Product category    |
| SUBCAT      | VARCHAR | Product subcategory |
| MAINTENANCE | VARCHAR | Maintenance flag    |

---