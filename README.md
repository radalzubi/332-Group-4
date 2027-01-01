# Group 4 ERP System

[![CI](https://github.com/radalzubi/332-Group-4/actions/workflows/ci.yml/badge.svg)](https://github.com/radalzubi/332-Group-4/actions/workflows/ci.yml)

**A course-built ERP interface for investigating supply-chain disruptions and company performance.**

I led Purdue IE 332’s six-person Group 4. My contributions included the [initial PHP interface](https://github.com/radalzubi/332-Group-4/commit/eb080a8), [shared database configuration](https://github.com/radalzubi/332-Group-4/commit/8362b4e), [demo login configuration](https://github.com/radalzubi/332-Group-4/commit/f0ea12b) and [CI tests](https://github.com/radalzubi/332-Group-4/commit/73b982a). The dashboards and SQL were a team effort. The [roster](#team), [progress notes](A3%20Documentation.txt) and original query files preserve those credits.

## Follow one late shipment

The [synthetic MySQL demo](demo/schema.sql) recreates the tables used by the PHP handlers. These fictional records were added for local review after the course. The original course database remains separate.

| Open this view | Look for | Check against the data |
| --- | --- | --- |
| Senior Manager → network | Four companies, four dependencies, average health 80 | Four current-quarter scores of 80, 70, 90 and 80 |
| Senior Manager → distributors | Demo Transit leads with 200 units and averages one day late | Shipment 101 delivered 120 on time. Shipment 102 delivered 80 two days late. |
| Supply Chain Manager → alerts | A route closure affects Demo Transit | Event 401 remains open. Event 402 ended after three days. |

[Run the demo](#running-locally) · [Read the SQL](demo/schema.sql) · [Inspect the checks](demo/check.sh)

## Features

### Senior Manager dashboard
A network-level view for spotting risk and financial health across the supply chain.

- **Network overview**: total companies, dependency connections, recent disruptions, average financial health for the current year, and breakdowns by company type and tier.
- **Critical companies**: ranks companies by criticality (downstream companies affected multiplied by high-impact disruption count), with search by name or ID.
- **Regional views**: disruption counts per region (continent), plus a "vulnerable regions" criticality chart.
- **Disruption frequency**: disruption counts over a chosen date range, optionally filtered by company.
- **Disruption lookups**: companies affected by a given disruption event, and all disruptions for a given company.
- **Distributor analytics**: top distributors by shipment volume, a distributor shipment plot, and average distributor delay time, with distributor detail lookup.
- **Financials**: average financial health by company over a date range, and company financials by region with per-company detail.
- **Add company**: creates a new company record along with its type-specific row (manufacturer, distributor or retailer).

### Supply Chain Manager dashboard
An operations view for monitoring disruptions and looking up individual companies.

- **Alerts**: ongoing disruptions (events with no recovery date, or a recovery date in the future), with a refresh button.
- **Disruption metrics**: high-impact disruption rate, average recovery time histogram, total downtime histogram, severity distribution, and disruption frequency.
- **Company info search** (separate page): company details and location, upstream and downstream dependencies, products supplied, transaction history over a selectable date range, on-time delivery rate, delay statistics, financial health and disruptions for the past year.
- **Update forms**: save edits to a company's name, type, and capacity or route count, and save transaction drafts.

## Architecture

The manager dashboards send an action to a PHP handler. Each handler verifies the session role, queries MySQL and returns JSON for the tables and charts.

- **`index.php`** handles session login, role checks and logout, and renders one of four views by `?page=`: `login`, `erp` (senior manager), `scm` (supply chain manager) and `company_search`. Access to each view is gated on the session role. The senior manager panels and their JavaScript live inline in this file.
- **AJAX handlers** receive an `action` parameter, dispatch to a function per feature, run the SQL through `mysqli` and return JSON. `ajax_handler_senior_managers.php` serves the senior dashboard and `ajax_handler_supply_chain_managers.php` serves the supply chain dashboard.
- **`script.js`** contains the login form handling and the supply chain manager logic: company search rendering, update forms, alerts and charts.
- **SQL**: the queries are also written out as MySQL stored procedures in the two `... SQL Queries - Natalie` files. The PHP handlers run their SQL directly rather than calling those procedures.

## Tech stack

- PHP with `mysqli` and PHP sessions
- MySQL, using joins, CTEs and aggregation across the data model
- JavaScript (no framework), HTML and CSS
- [Chart.js](https://www.chartjs.org/) and [Plotly.js](https://plotly.com/javascript/), both loaded from a CDN

## Data model

The [demo schema](demo/schema.sql) defines `Company`, `Location`, `DependsOn`, `Manufacturer`, `Distributor`, `Retailer`, `Product`, `SuppliesProduct`, `Shipping`, `Receiving`, `InventoryTransaction`, `InventoryAdjustment`, `FinancialReport`, `DisruptionEvent`, `DisruptionCategory` and `ImpactsCompany`. The supply chain handler also creates `CompanyUpdates` and `TransactionDrafts` on first use.

## Repository layout

| File | Purpose |
| --- | --- |
| `index.php` | Login, session and role checks, page views, and senior manager front end |
| `script.js` | Login handling and supply chain manager front end |
| `style.css` | Styling |
| `ajax_handler_senior_managers.php` | JSON API for the senior manager dashboard |
| `ajax_handler_supply_chain_managers.php` | JSON API for the supply chain manager dashboard |
| `config.php` | Shared MySQL connection, configured from `DB_*` environment variables |
| `legacy/` | Earlier handler versions and a fake-data debug stub, kept for reference; not used by the front end |
| `Senior Manager Module SQL Queries - Natalie`, `Supply Chain Module SQL Queries - Natalie` | Stored-procedure versions of the module queries |
| `A3 Documentation.txt` | Short team progress log and notes |

## Running locally

Use Bash, PHP 8.4 with `mysqli` and `mysqlnd`, curl and a running local Docker engine. Start the demo from the repository root.

```bash
bash demo/run.sh
```

Open [the local app](http://127.0.0.1:8088/index.php). The terminal prints a fresh login for each role. The script starts an isolated MySQL 8.4 container on a random loopback port and serves the active PHP and frontend files on port 8088. The first run downloads the database image. Charts load from external CDNs.

Press Ctrl+C to stop the server and discard the demo database. This academic application uses temporary demo accounts. Keep it local and use fictional data.

To check both roles against a new database, install `jq` and run the following check.

```bash
bash demo/run.sh --check
```

The [CI workflow](.github/workflows/ci.yml) runs the same checks alongside PHP lint, JavaScript syntax checks and login tests without MySQL. The checks cover the example totals, unresolved alerts, a shipment location filter and rejection of requests from the wrong role.

To use a separate empty development database, load `demo/schema.sql` once and set `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` and `DB_PASSWORD`. Configure each demo account through `DEMO_SENIOR_USERNAME`, `DEMO_SENIOR_PASSWORD`, `DEMO_SCM_USERNAME` and `DEMO_SCM_PASSWORD`. A role without both values cannot log in.

## Team

Built by Group 4:

- [radalzubi](https://github.com/radalzubi) (project lead)
- [ryder-aldrich](https://github.com/ryder-aldrich)
- [natalie-elizabeth-anderson](https://github.com/natalie-elizabeth-anderson)
- [tantoadeleye](https://github.com/tantoadeleye)
- [anushkaheda](https://github.com/anushkaheda)
- [john307810-maker](https://github.com/john307810-maker)
