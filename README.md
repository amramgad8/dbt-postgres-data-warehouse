<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/readme/header-dark.svg">
  <img src=".github/readme/header-light.svg" width="100%" alt="Project header">
</picture>

<sub><a href="#business-objective">Objective</a> · <a href="#architecture">Architecture</a> · <a href="#implemented-components">Components</a> · <a href="#repository-structure">Structure</a> · <a href="#run-locally">Run locally</a> · <a href="#design-documentation">Docs</a></sub>

</div>

An analytics engineering project that integrates customer, product and sales information from CRM and ERP sources into a layered PostgreSQL warehouse. The repository includes transformation models, historical snapshots, data quality tests and business/technical design documentation.

## Business objective

Create consistent cross-system reporting datasets, preserve historical source changes and expose reliable sales measures for downstream analytics.

## Architecture

```mermaid
flowchart LR
    A[CRM sources] --> C[Bronze]
    B[ERP sources] --> C
    C --> D[Staging views]
    D --> E[Silver tables]
    D --> F[Customer and product snapshots]
    E --> G[Customer dimension]
    E --> H[Product dimension]
    E --> I[Sales fact]
    G --> I
    H --> I
    I --> J[BI consumption]
```

Snapshots preserve source history separately; the current gold dimensions should not be assumed to implement historical point-in-time joins.

## Implemented components

| Layer | Purpose |
| --- | --- |
| Bronze | Six CRM and ERP source models |
| Staging | Standardized source views |
| Snapshots | Customer and product change tracking |
| Silver | Cleaned and integrated source entities |
| Gold | Customer and product dimensions and incremental sales fact |
| Quality | Schema tests and custom positive-sales assertion |

### Dimensional model

- `dim_customers`: customer identity, demographics and geography.
- `dim_products`: product attributes and classifications.
- `fact_sales`: intended grain of one row per sales order line; customer/product keys, order dates, quantity, unit price and sales amount.

The sales fact uses an MD5-based order/product key, incremental filtering by ingestion timestamp, B-tree index configuration and a PostgreSQL range-partition creation macro. Validate key uniqueness against the actual source order-line grain before relying on incremental deduplication.

## Repository structure

| Path | Contents |
| --- | --- |
| [models/](models/) | Bronze, staging, silver and gold transformations |
| [snapshots/](snapshots/) | Historical customer and product snapshots |
| [macros/](macros/) | Schema naming and sales partitioning logic |
| [tests/](tests/) | Custom sales validation |
| [reference_sql/](reference_sql/) | Reference transformation SQL |
| [docs/](docs/) | Business and engineering specifications |

## Run locally

Prerequisites: PostgreSQL, a Python environment, a compatible dbt-postgres adapter, and six populated source tables described in [sources.yml](models/sources.yml). Source data and a configured dbt profile are not supplied in this repository.

1. Install the adapter in an isolated environment (`pip install dbt-postgres`).
2. Configure a local dbt profile named `dw_project` using your own database credentials. Keep credentials outside Git.
3. Confirm source database/schema names match the local environment.
4. From the repository root, run:

```bash
dbt debug
dbt build
dbt docs generate
dbt docs serve
```

## Data quality and engineering review

The repository contains not-null, uniqueness, accepted-value and relationship tests, plus a singular test for positive sales. These are implemented test definitions, not evidence of a successful execution in a particular environment.

Known follow-up items:

- Align the documented `dim_locations` model with the actual implemented gold models.
- Reconcile gold schema key descriptions with the MD5 key implementation.
- Verify incremental partition lifecycle, late-arriving updates and fact grain with representative source data.
- Validate historical joins if SCD Type 2 consumption is required downstream.

## Design documentation

- [Business requirements](docs/01_business_prd.md)
- [Technical design](docs/02_technical_design.md)
- [Data catalog](docs/03_data_catalog.md)
- [Source-to-target mapping](docs/04_source_target_mapping.md)

**Status:** Portfolio implementation; runtime validation requires a configured PostgreSQL source environment.
