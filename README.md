# Marketplace Analytics Lakehouse

An end-to-end data engineering project that ingests e-commerce data from multiple source types, processes it through a medallion lakehouse on Delta Lake, and serves tested, analytics-ready models built with dbt. Orchestrated with Airflow and designed to run fully locally for free, with an optional cloud deployment on AWS and Databricks.

> **Status:** In development (Phase 1 of 9: Foundation). See the [roadmap](#roadmap).

## Business problem

A Brazilian online marketplace keeps orders in a production Postgres database, receives customer reviews as CSV files, and needs exchange rates from an external API. Analysts build reports in spreadsheets, so metrics disagree between teams. This project builds one reliable platform that answers:

- What is our daily revenue, and how is it trending?
- Which sellers and regions have late deliveries?
- Which product categories are growing?
- Are customers coming back?

## Target architecture

```mermaid
flowchart TD
    A[Postgres OLTP] --> D[Landing zone]
    B[REST API: exchange rates] --> D
    C[CSV drops: reviews] --> D
    D --> E[Bronze: raw Delta tables]
    E --> F[Silver: cleaned, deduplicated, typed]
    F --> G[Gold: dbt dimensional marts]
    G --> H[Dashboard]
    J[Airflow] -. orchestrates .-> D
    J -. orchestrates .-> E
    J -. orchestrates .-> G
```

The landing zone and compute targets are configuration, not code: **local mode** uses MinIO and local Spark and is free and permanent, while **cloud mode** uses AWS S3 and Databricks.

## Tech stack

| Layer | Technology | Purpose |
|---|---|---|
| Source system | PostgreSQL 16 (Docker) | Simulated production database |
| Orchestration | Apache Airflow | Scheduling, retries, backfills |
| Ingestion | Python | Incremental extraction from Postgres, API, and files |
| Storage | S3-compatible object storage | Immutable raw landing zone |
| Processing | PySpark, Delta Lake | Bronze and silver layers, `MERGE` upserts |
| Transformation | dbt | Gold star schema, tests, documentation |
| Infrastructure | Terraform | Reproducible cloud resources |
| CI/CD | GitHub Actions | Lint, test, and `dbt build` on pull requests |

Only the source system is implemented so far. Everything else is planned in the roadmap below.

## Data source

[Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): about 100k orders across 9 related files, 6 of which are loaded into the source database and 3 of which stay as CSV drops (2016 to 2018). A simulator will replay the history one business day at a time so the pipeline behaves like a live daily system.

The source database structure is documented in [docs/source-schema.md](docs/source-schema.md).

## Getting started

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and **running** (wait until it reports the engine is running)
- Git

### 1. Configure environment

Copy the template to a real `.env` file (this file is git-ignored and never committed):

```powershell
# Windows PowerShell
Copy-Item .env.example .env
```

```bash
# macOS / Linux
cp .env.example .env
```

Open `.env` and set `POSTGRES_PASSWORD` to your own value. Use letters and digits only: characters like `$` and `#` can be misread in `.env` files and cause confusing login errors. The other defaults can stay as they are.

### 2. Start the database

```bash
docker compose up -d
docker compose ps
```

Run `docker compose ps` again after about 20 seconds. The status should change from `starting` to `healthy`. The database is bound to `127.0.0.1` only, so it is not reachable from other machines on your network.

Run this only after `docker compose ps` shows `healthy`.
### 3. Verify the connection

Use the user and database names from your `.env` (the values from the template are shown):

```bash
docker compose exec postgres psql -U marketplace_user -d marketplace -c "SELECT version();"
```

A successful run prints a line starting with `PostgreSQL 16`.

### 4. Load the data

Download the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
(free Kaggle account) and extract the 9 CSV files into `data/raw/`. Then run the loader:

```powershell
# Windows PowerShell
Get-Content scripts\load_data.sql | docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U marketplace_user -d marketplace
```

```bash
# macOS / Linux
docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U marketplace_user -d marketplace < scripts/load_data.sql
```

You should see six `COPY` lines (99441, 3095, 32951, 99441, 112650, 103886 rows). The
loader is a full refresh in a single transaction, so it is safe to re-run.

### 5. Stop

```bash
docker compose down      # removes the container and network, KEEPS your data
docker compose down -v   # also deletes the data volume: use to reset to an empty database
```

### Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `POSTGRES_... is not set` | `.env` is missing. Run the copy command in step 1. |
| `port is already allocated` | Another service uses the port. Change `POSTGRES_PORT` in `.env`. |
| `password authentication failed` after changing the password | Postgres reads the password only when the data volume is first created. Run `docker compose down -v`, then `docker compose up -d`. This deletes the data. |

## Design principles

- **Idempotent:** re-running a job for the same date produces the same result, with no duplicates.
- **Incremental:** only new or changed data is processed.
- **Immutable raw layer:** source data is never modified, so everything can be reprocessed.
- **Fail fast:** missing configuration stops the stack immediately with a clear message.
- **Tested:** unit tests for Python, dbt tests for models, quality checks between layers.
- **Reproducible:** containerized local setup and infrastructure as code.

## Repository structure

Currently in the repo:

```
marketplace-lakehouse/
├── data/                # Local data (contents git-ignored)
│   ├── landing/
│   └── raw/
├── docker-compose.yml   # Local services
├── .env.example         # Required configuration, placeholders only
├── .gitignore
└── README.md
```

Planned, and added as each phase needs them: `src/marketplace/` (ingestion and
processing), `tests/`, `airflow/dags/`, `dbt/`, `infra/terraform/`, `docker/`,
`scripts/`, `docs/`, and `.github/workflows/`.

## Roadmap

| Phase | Scope | Status |
|---|---|---|
| 1 | Foundation: repo, Postgres source system, dataset load | In progress |
| 2 | Ingestion: Python extractors, tests | Planned |
| 3 | Orchestration: Airflow DAGs, backfills | Planned |
| 4 | Storage: object-storage landing zone, secrets handling | Planned |
| 5 | Lakehouse: bronze and silver with PySpark and Delta | Planned |
| 6 | Modeling: dbt star schema, tests, SCD2 | Planned |
| 7 | Quality and observability: validation, alerts | Planned |
| 8 | Automation: Terraform, GitHub Actions | Planned |
| 9 | Delivery: dashboard, docs, demo | Planned |

## Cost

Local mode runs entirely in Docker and costs nothing. Cloud mode is designed to stay within free-tier limits and tear down after each session. Costs will be documented here as the cloud phases are built.
