# Marketplace Analytics Lakehouse

An end-to-end data engineering project that ingests e-commerce data from multiple source types, processes it through a medallion lakehouse on Databricks and Delta Lake, and serves tested, analytics-ready models built with dbt. Orchestrated with Airflow, deployed on AWS, and provisioned with Terraform.

> **Status:** In development (Phase 1 of 9: Foundation)

## Business problem

A Brazilian online marketplace has orders in a production Postgres database, customer reviews arriving as CSV files, and exchange rates from an external API. Analysts build reports in spreadsheets, so metrics disagree between teams. This project builds a single, reliable platform that answers:

- What is our daily revenue, and how is it trending?
- Which sellers and regions have late deliveries?
- Which product categories are growing?
- Are customers coming back?

## Architecture

```mermaid
flowchart TD
    A[Postgres OLTP] --> D[S3 landing zone]
    B[REST API: exchange rates] --> D
    C[CSV drops: reviews] --> D
    D --> E[Bronze: raw Delta tables]
    E --> F[Silver: cleaned, deduplicated, typed]
    F --> G[Gold: dbt dimensional marts]
    G --> H[Dashboard]
    G --> I[Athena ad hoc SQL]
    J[Airflow] -. orchestrates .-> D
    J -. orchestrates .-> E
    J -. orchestrates .-> G
```

## Tech stack

| Layer | Technology | Purpose |
|---|---|---|
| Orchestration | Apache Airflow | Scheduling, retries, backfills |
| Ingestion | Python | Incremental extraction from Postgres, API, and files |
| Storage | AWS S3 | Immutable raw landing zone |
| Processing | PySpark, Delta Lake on Databricks | Bronze and silver layers, `MERGE` upserts |
| Transformation | dbt | Gold star schema, tests, documentation |
| Infrastructure | Terraform | Reproducible AWS resources |
| CI/CD | GitHub Actions | Lint, test, and `dbt build` on pull requests |
| Local runtime | Docker Compose | One-command local environment |

## Data source

[Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): about 100k orders across 9 related tables (2016 to 2018). Historical data is replayed one business day at a time by a simulator so the pipeline behaves like a live daily system.

## Design principles

- **Idempotent:** re-running a job for the same date produces the same result, with no duplicates.
- **Incremental:** only new or changed data is processed.
- **Immutable raw layer:** source data is never modified, so everything can be reprocessed.
- **Tested:** unit tests for Python, schema and data tests for dbt, and quality checks between layers.
- **Reproducible:** infrastructure as code and containerized local setup.

## Repository structure

```
marketplace-lakehouse/
├── .github/workflows/   # CI pipelines
├── airflow/dags/        # Orchestration
├── dbt/                 # Gold layer models and tests
├── docker/              # Dockerfiles and Compose config
├── docs/                # Architecture and decision records
├── infra/terraform/     # AWS infrastructure
├── scripts/             # Utility scripts
├── src/marketplace/     # Ingestion and processing code
├── tests/               # pytest suite
└── data/                # Local data (git-ignored)
```

## Getting started

TODO: prerequisites, setup steps, and the single command that starts the stack.

## Roadmap

| Phase | Scope | Status |
|---|---|---|
| 1 | Foundation: repo, Postgres source system | In progress |
| 2 | Ingestion: Python extractors, tests | Planned |
| 3 | Orchestration: Airflow DAGs, backfills | Planned |
| 4 | Cloud storage: S3, IAM, secrets | Planned |
| 5 | Lakehouse: bronze and silver with PySpark and Delta | Planned |
| 6 | Modeling: dbt star schema, tests, SCD2 | Planned |
| 7 | Quality and observability: validation, alerts, cost tracking | Planned |
| 8 | Automation: Terraform, GitHub Actions | Planned |
| 9 | Delivery: dashboard, docs, demo | Planned |

## Design decisions

TODO: link to `docs/decisions/` as ADRs (architecture decision records) are written. For example: why Delta over plain Parquet, why dbt for the gold layer.

## Data quality and testing

TODO: describe validation rules, dbt tests, and how failures are surfaced.

## Cost

TODO: estimated monthly cost and the controls in place (cluster auto-termination, S3 lifecycle rules).

## Limitations and future improvements

TODO: be honest here. Reviewers value this section.

## License

TODO