# Parcel Analytics - dbt project

![dbt CI](https://github.com/somideoluwatosin/parcel-analytics/actions/workflows/dbt-ci.yml/badge.svg)

An analytics engineering project that turns raw parcel tracking scans into tested, documented models answering a logistics question: **which carriers and hubs deliver on time against their SLA?**

Built with **dbt Core** on **DuckDB**, with data tests, documentation and **CI on GitHub Actions** that rebuilds and tests every model on each push.

> The data is synthetic (5 fictional carriers, 3 hubs, 2,000 parcels, ~11,800 scan events), generated to look like real tracking data, including stuck parcels, customs holds and deliberate duplicate scans.

## Lineage

```mermaid
flowchart LR
  subgraph Seeds
    rc[raw_carriers]
    rh[raw_hubs]
    rp[raw_parcels]
    rs[raw_scan_events]
  end
  subgraph Staging
    sc[stg_carriers]
    sh[stg_hubs]
    sp[stg_parcels]
    ss[stg_scan_events]
  end
  subgraph Intermediate
    im[int_parcel_milestones]
  end
  subgraph Marts
    dc[dim_carriers]
    dh[dim_hubs]
    fj[fct_parcel_journeys]
    fs[fct_scan_events - incremental]
    mc[mart_sla_by_carrier]
    mh[mart_sla_by_hub]
  end
  rc --> sc --> dc
  rh --> sh --> dh
  rp --> sp
  rs --> ss --> im
  sp --> fj
  im --> fj
  ss --> fs
  sp --> fs
  fj --> mc
  dc --> mc
  fj --> mh
  dh --> mh
```

## Models

| Layer | Model | What it does |
|---|---|---|
| Staging | `stg_carriers`, `stg_hubs`, `stg_parcels` | Clean, typed copies of the raw tables |
| Staging | `stg_scan_events` | Removes duplicate scans with a `row_number()` window over parcel, event type, hub and timestamp |
| Intermediate | `int_parcel_milestones` | One row per parcel with the first time it reached each milestone, customs holds and last scan |
| Marts | `dim_carriers`, `dim_hubs` | Dimension tables |
| Marts | `fct_parcel_journeys` | One row per parcel: SLA deadline, delivered time, on-time flag, delivery hours, journey status |
| Marts | `fct_scan_events` | Incremental fact table - after the first run, only new scans are processed |
| Marts | `mart_sla_by_carrier`, `mart_sla_by_hub` | On-time %, average delivery hours, customs holds and undelivered parcels |

## Data quality

**52 checks run on every build**, including:

- `unique` and `not_null` on every key
- `relationships` - every parcel's carrier and hub exists, every scan belongs to a real parcel
- `accepted_values` - SLA days, scan types and journey statuses
- Custom tests: no duplicate scans after cleaning, no parcel delivered before it was created, on-time % always between 0 and 100

## Run it locally

```bash
git clone https://github.com/somideoluwatosin/parcel-analytics.git
cd parcel-analytics
python -m venv .venv
# Windows: .venv\Scripts\activate    macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cd parcel_analytics
dbt build --profiles-dir ci      # seeds, models and all tests
dbt docs generate --profiles-dir ci
dbt docs serve --profiles-dir ci # browse models and the lineage graph
```

## CI

`.github/workflows/dbt-ci.yml` runs on every push and pull request: it installs pinned dbt versions, parses the project, runs `dbt build` (all seeds, models and tests) and generates the docs. A failing test fails the pipeline.

## Tech

dbt Core · DuckDB · SQL (window functions, CTEs, incremental models) · data testing · GitHub Actions

## Next steps

- Snapshot carrier details to track changes over time (SCD Type 2)
- Run the same project on Snowflake with a second profile
- Add a small dashboard on top of the marts
