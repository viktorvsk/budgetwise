# Budgetwise

A personal budget tracker that does more than record what you spent — it **projects where your balance is heading**.

Log income and expense transactions, organise them into categories, and create projections that forecast your balance forward based on recurring items and assumptions. A dashboard ties it together so you can see current state and trajectory at a glance.

## Features

- Transactions with categories (`/transactions`, `/categories`)
- Balance **projections / forecasting** (`/projections`, `/settings`)
- Dashboard overview (`/`)
- Installable PWA with a dark, mobile-friendly UI

## Tech

Built on a Rails 8.1 + Hotwire (Turbo/Stimulus) stack with Tailwind v4 / DaisyUI, PostgreSQL, and Solid Queue/Cache/Cable.

## Getting started

```sh
cp env.example .env   # adjust DB / secrets as needed
docker compose up
```

The `setup` container prepares the database and seeds sample data before the app boots. Then open http://localhost:3000.

To run it the plain Rails way instead:

```sh
bin/setup
bin/dev
```
