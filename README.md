# 🌐 Website Traffic Analysis Dashboard (Power BI + SQL)

[![CI](https://github.com/kevalrakholiya/Web_Traffic_Analysis/actions/workflows/ci.yml/badge.svg)](https://github.com/kevalrakholiya/Web_Traffic_Analysis/actions/workflows/ci.yml)
![DuckDB](https://img.shields.io/badge/DuckDB-star%20schema-FFF000?logo=duckdb&logoColor=black)
![Power BI](https://img.shields.io/badge/Power%20BI-report-F2C811)

A comprehensive **Website Traffic Analysis Dashboard** built using **Power BI** with data sourced and transformed via **SQL**. This project delivers actionable insights into user behavior, engagement patterns, and traffic performance across multiple dimensions including devices, regions, and acquisition channels.

---

## 📊 Executive Overview

This dashboard enables **data-driven decision-making** by providing a 360° view of website performance. It is designed for **digital marketers, product teams, and business stakeholders** to:

- Monitor user engagement trends  
- Identify drop-off points and optimization opportunities  
- Evaluate marketing channel effectiveness  
- Understand audience distribution across geography and devices  

---

## 🎯 Business Objectives

- Improve **user engagement and retention**
- Optimize **traffic acquisition strategies**
- Identify **high-performing regions and segments**
- Reduce **bounce rates and session drop-offs**
- Enhance **device and browser experience**

---

## 📈 Key Metrics

- **Session Duration:** Total and average time users spend on the website  
- **Bounce Rate:** Percentage of users leaving after a single interaction  
- **Page Views:** Total number of pages viewed across sessions  
- **Traffic Sources:** Performance across organic, paid, social, email, and referral channels  
- **Device Distribution:** Engagement split across desktop, mobile, and tablet  
- **Geographical Metrics:** Regional and city-level performance insights  

---

## 🔍 Dashboard Capabilities

### 1. Session Duration Analysis
- Time-series analysis (monthly & quarterly trends)  
- Device-level engagement comparison  
- Regional performance breakdown  

---

### 2. Bounce Rate Insights
- Trend analysis to monitor retention performance  
- Device-based bounce rate comparison  
- Content-level engagement diagnostics  

---

### 3. Page Views Performance
- Total page view tracking across time  
- Source-wise contribution analysis  
- Device-level consumption patterns  

---

### 4. Traffic Source Analytics
- Channel performance benchmarking  
- Organic vs referral vs paid traffic insights  
- Session quality comparison by source  

---

### 5. Geographical Intelligence
- City-level performance analysis  
- Regional comparison (North, South, East, West)  
- Market expansion opportunity identification  

---

### 6. Device & Browser Analysis
- Device usage distribution  
- Engagement comparison across platforms  
- Browser-specific performance insights  

---

## 🖼️ Dashboard Preview

| Overview | Engagement | Audience |
|---|---|---|
| ![Report page 1](report1.png) | ![Report page 2](report2.png) | ![Report page 3](report3.png) |

---

## 🏗️ Architecture

The raw extracts are modeled as a **star schema** and loaded into **DuckDB** by a small Python pipeline. Every build runs data-quality checks before any query is allowed to run, and the same SQL that feeds the Power BI visuals is versioned under `sql/analysis/` and tested in CI.

```mermaid
flowchart LR
    subgraph Raw[data/ · CSV extracts]
        T[Website_Traffic_Data]
        D[Device_Lookup]
        G[Geo_Lookup]
        S[Source_Lookup]
    end
    subgraph WH[DuckDB warehouse]
        F[(fact_traffic)]
        DD[(dim_date)]
        DV[(dim_device)]
        DG[(dim_geo)]
        DS[(dim_source)]
    end
    Q{{10 data-quality checks}}
    R[21 analysis queries<br/>sql/analysis]
    PBI[Power BI report]
    T --> F
    D --> DV
    G --> DG
    S --> DS
    T -. calendar .-> DD
    DV & DG & DS & DD --- F
    F --> Q --> R --> PBI
```

**Star schema** (`sql/ddl/01_star_schema.sql`)

| Table | Grain | Key columns |
|---|---|---|
| `fact_traffic` | one row per session | `session_id`, FKs to every dimension, `session_duration_sec`, `page_views`, `is_bounce` |
| `dim_date` | one row per calendar day | `year`, `quarter`, `month_name`, `day_name`, `is_weekend` |
| `dim_device` | device | `device_type`, `content_segment`, `device_browser` |
| `dim_geo` | location | `location_country`, `location_region`, `location_city` |
| `dim_source` | traffic source | `source_type`, `source_campaign` |

Foreign keys are enforced by DuckDB on load, so a session pointing at an unknown device, location or source fails the build.

**Data-quality checks** (`webtraffic/warehouse.py`): rows loaded, no null keys, unique session ids, every device/location/source/date key resolves, non-negative durations, at least one page view per session, and a consistent bounce flag.

**From MySQL to DuckDB:** the original analysis was written in MySQL (kept verbatim in [`docs/original_mysql_queries.sql`](docs/original_mysql_queries.sql)). The DuckDB versions replace `str_to_date` parsing with the date dimension, compute bounce rate in a single pass instead of a self-join CTE, and fix two queries whose output did not match their titles (top-5 cities by page views and by sessions).

---

## 🛠️ Tech Stack

- **Data Modeling:** Star schema (fact and dimension tables) in **DuckDB**
- **Data Engineering:** Python loader with enforced foreign keys and data-quality checks
- **Analytics SQL:** 21 versioned queries behind the report (`sql/analysis/`)
- **Data Visualization:** **Power BI**
- **Quality:** pytest, ruff, GitHub Actions CI

---

## 🚀 Key Insights Delivered

Figures below come from `python -m webtraffic report` on the 731 sessions in `data/` (Jan 2020 – Dec 2021).

- **Bounce rate is 9.58% overall**, with an average of 3.45 page views and about 11 minutes per session.
- **Organic traffic is the strongest channel**: 5.43% bounce rate, versus 12.28% for referral and 12.00% for paid.
- **Desktop has the highest bounce rate (11.54%)**, ahead of laptop (10.00%) and mobile (9.09%), which points UX work at the desktop experience.
- **South and North regions drive about two thirds of engagement** (34.6% and 33.6% of session time), while the East has the lowest bounce rate (4.60%).
- **Chennai leads every volume metric** (sessions, page views, session time) but also has the highest city bounce rate (16.22%).
- **Bounce rate fell to 3.26% in Q4 2021**, the lowest quarter in the two-year window.

---

## 🗂️ Project Structure

```text
Web_Traffic_Analysis/
├── data/                          # raw CSV extracts (fact + 3 lookups)
├── sql/
│   ├── ddl/01_star_schema.sql     # star schema with PK/FK constraints
│   ├── ddl/02_load.sql            # CSV -> staging -> dimensions -> fact
│   └── analysis/                  # 21 report queries (DuckDB)
├── webtraffic/                    # Python package: build, checks, report CLI
├── tests/                         # warehouse and query tests
├── docs/original_mysql_queries.sql
├── web traffic report.pbix        # Power BI report
├── Sql_ Queries.docx              # original query notes
└── report1-3.png, website.png     # report screenshots
```

---

## ⚡ Quickstart

```bash
python -m venv .venv && source .venv/bin/activate
pip install -e ".[dev]"

python -m webtraffic build                    # build build/web_traffic.duckdb + run checks
python -m webtraffic report                   # print every analysis query
python -m webtraffic report --export out/     # ...or write one CSV per query
```

---

## ✅ Testing

```bash
pytest -q          # 56 tests
ruff check .
```

The tests rebuild the warehouse from scratch and check that every CSV row lands, all quality checks pass, every query returns its declared columns, rates stay between 0 and 100, regional shares sum to 100%, and the quarterly trend reconciles with the KPI totals. They also inject a bad device key and a negative duration to prove the build rejects them. CI runs the same steps on every push.

---

## 💡 Strategic Value

This project demonstrates the ability to:

- Translate raw data into **business insights**
- Build **executive-level dashboards**
- Apply **analytical thinking to real-world marketing problems**
- Deliver **scalable BI solutions** for decision-makers  

---

## 📌 Future Enhancements

- Incremental loads from **GA4 APIs** into the same star schema  
- Advanced **predictive modeling for user retention**  
- Implementation of **cohort and funnel analysis**  
- AI-driven anomaly detection for traffic patterns

---

## Author

**Keval Rakholiya**: designed and built this project end to end, from data preparation and modeling through testing, CI and documentation.

[Portfolio](https://kevalrakholiya.com) · [LinkedIn](https://www.linkedin.com/in/kevalrakholiya/) · [GitHub](https://github.com/kevalrakholiya)
