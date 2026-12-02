# Portfolio Tracker

[![CI](https://github.com/SharjunA/portfolio-tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/SharjunA/portfolio-tracker/actions/workflows/ci.yml)

A Python-based portfolio analytics application that reconstructs investment positions from a PostgreSQL transaction ledger, retrieves market prices, calculates unrealised P&L and automates portfolio reporting.

## Features

- Transaction-based portfolio reconstruction using weighted-average costing.
- Market-data integration through Yahoo Finance (`yfinance`).
- Local price caching with a 15-minute TTL and automatic retries.
- Investment valuation, unrealised P&L and portfolio returns.
- Terminal and Excel reports with historical CSV snapshots.
- Scheduled reporting with optional visualisations.
- Automated testing using Pytest.
- Docker-based PostgreSQL environment.

## Tech Stack

| Component | Technology |
|---|---|
| Language | Python |
| Database | PostgreSQL |
| Database Driver | psycopg2 |
| Market Data | yfinance |
| Reporting | openpyxl, Matplotlib (optional) |
| Testing | Pytest |
| Infrastructure | Docker Compose |

## Architecture

```mermaid
flowchart TD
    A[CLI / Scheduler] --> B[Portfolio Repository]
    C[(PostgreSQL)] --> B
    B --> D[Position Calculator]
    D --> E[Portfolio]
    E --> F[Market Data Fetcher]
    F <--> G[JSON Cache]
    F <--> H[Yahoo Finance]
    F --> I[Portfolio Summary]
    I --> J[Terminal Report]
    I --> K[Excel Report]
    I --> L[CSV History]
```

PostgreSQL serves as the source of truth:

- `transactions` stores historical BUY and SELL records.
- `instruments` stores instrument metadata and market-data symbols.

Current positions are derived from transaction history rather than maintained independently. Financial calculations are separated from database access and external services for maintainability and testability.

## Project Structure

```text
portfolio-tracker/
├── config/       # Configuration and static fallback
├── core/         # Financial calculations and market data
├── db/           # Database access, migrations and seeds
├── reports/      # Terminal, Excel and chart generation
├── scheduler/    # Scheduled reporting and alert rules
├── tests/        # Automated tests
├── utils/        # Logging and formatting
├── data/         # Cache, exports and historical snapshots
├── main.py
├── docker-compose.yml
├── requirements.txt
└── .env.example
```

## Getting Started

**Prerequisites:** Python, Docker and Docker Compose.

### 1. Configure the environment

```powershell
Copy-Item .env.example .env
```

Update the database credentials in `.env`.

### 2. Install dependencies

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

For optional chart generation:

```powershell
python -m pip install matplotlib
```

### 3. Start PostgreSQL

```powershell
docker compose up -d database
```

### 4. Initialise the database

Once PostgreSQL is ready, apply the migrations and seed files in the following order:

```powershell
$files = @(
    "db/migrations/001_initial_schema.sql",
    "db/migrations/002_instruments.sql",
    "db/seed/instruments.sql",
    "db/seed/transactions.sql"
)

foreach ($file in $files) {
    Get-Content $file | docker compose exec -T database sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
    if ($LASTEXITCODE -ne 0) { throw "Failed: $file" }
}
```

Run these initialization scripts only once on a fresh database.

## Usage

```powershell
# Generate terminal and Excel reports
python main.py

# Generate terminal report only
python main.py --report terminal

# Bypass cached prices
python main.py --no-cache

# Run scheduled reporting every 30 minutes
python scheduler/auto_report.py --loop --interval 30
```

PostgreSQL is the default data source. Use `--source static` for the legacy compatibility fallback.

Reports and historical snapshots are stored under `data/`.

## Testing

```powershell
python -m pytest -q
```

Tests cover financial calculations, transaction aggregation, repository behaviour, price-fetch handling and alert rules.

Database dependencies are simulated using fake connections and cursors. A running PostgreSQL instance is not required for the existing unit tests.

## Limitations & Roadmap

Market prices may be delayed, and unavailable prices are excluded from market-value and P&L calculations, resulting in partial valuations.

Planned improvements:

- [ ] Realised P&L and dividend analytics
- [ ] Corporate-action handling
- [ ] Improved market-data validation and reliability
- [ ] Database and API integration testing
- [ ] REST API and multi-user support
- [ ] Web-based portfolio dashboard
