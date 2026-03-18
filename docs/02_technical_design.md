# 02_Technical_Design_Data_Warehouse.md

## Technical Architecture Specification

---

# 1. Technology Stack

| Component             | Technology             |
| --------------------- | ---------------------- |
| Database              | PostgreSQL             |
| Local Environment     | WSL                    |
| Transformation Engine | dbt-core               |
| Development IDE       | Antigravity IDE        |
| Database Client       | DBeaver                |
| Architecture Pattern  | Medallion Architecture |
| History Tracking      | dbt Snapshots          |

---

# 2. Architectural Pattern

The system will follow **Medallion Architecture**.

```
Source Systems
      │
      ▼
Bronze (Raw Data)
      │
      ▼
Staging (Standardized Views)
      │
      ▼
Snapshots (SCD Type 2)
      │
      ▼
Silver (Clean Integrated Data)
      │
      ▼
Gold (Star Schema Analytics Layer)
```

---

# 3. Data Layers

## Bronze Layer

Purpose:
Store raw source data exactly as received.

Characteristics:

* minimal transformation
* traceability
* source fidelity
* used for debugging and lineage

---

## Staging Layer

Purpose:
Standardize and prepare source data.

Key transformations:

* rename columns to snake_case
* cast data types
* remove whitespace
* normalize formats

Audit columns added:

```
dw_source_system
dw_inserted_at
```

Materialization:
**Views**

---

## Snapshot Layer

Purpose:
Track historical changes in dimension entities.

Implementation:
**dbt snapshots**

Fields automatically created:

```
dbt_valid_from
dbt_valid_to
dbt_updated_at
```

Entities tracked:

* customers
* products

---

## Silver Layer

Purpose:
Clean, conform, and integrate datasets.

Key operations:

* deduplication
* business rule standardization
* source integration
* domain normalization

Materialization:
**Tables**

---

## Gold Layer

Purpose:
Expose analytics-ready star schema.

Models created:

```
dim_customers
dim_products
dim_locations
fact_sales
```

All dimensions use **surrogate keys**.

---

# 4. Data Quality Controls

Minimum dbt tests:

* not_null
* unique
* relationships

Advanced tests:

* non-negative sales validation
* gender domain validation
* country standardization
* orphan fact checks

---

# 5. Documentation

The project must generate:

* dbt documentation site
* data lineage graph
* column-level data dictionary

---