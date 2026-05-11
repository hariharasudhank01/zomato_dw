# Restaurant Analytics Data Warehouse
 
An end-to-end star schema data warehouse that ingests raw Zomato restaurant data, normalises and transforms it using dbt Core, and analyses Indian restaurant performance across cuisine, city, and delivery behaviour.
 
## Problem Statement
 
India is Zomato's largest market with thousands of restaurants across multiple cities. Restaurant owners, investors, and food analysts struggle to understand what drives ratings, popularity, and value across different Indian cities and cuisines.
 
The goal of this data warehouse is to answer the following questions:
 
- Which cuisines and cities consistently produce the highest rated restaurants in India?
- Which cities offer the best value for money based on cost vs rating?
- Does offering online delivery impact a restaurant's votes and rating across Indian cities?

## Data Description
 
The dataset is a flat CSV file containing restaurant name, cuisines available, location, average cost for two persons, and rating — with Restaurant ID as the unique identifier. The raw file was sourced from Kaggle's Zomato Restaurants dataset and filtered to Indian restaurants only (8,652 restaurants, 17,854 rows after 1NF cuisine normalisation).
 
## Architecture
 
```
Raw CSV → [Bronze] → PostgreSQL → [Silver / dbt staging] → [Gold / dbt marts] → SQL Analysis
```
 
The ETL pipeline follows the Medallion Architecture, divided into three layers:
 
### Bronze Layer
The raw CSV file was normalised using Python — unique IDs were generated for address, rating, price, and cuisines. Multi-valued cuisine strings were split into atomic values (1NF). The normalised file was loaded into PostgreSQL as a single raw table.
 
### Silver Layer
A dbt staging model (`stg_zomato`) was created to clean the raw data — renaming columns to snake_case, assigning correct data types, and filtering out null restaurant names.
 
### Gold Layer
The staging table was modelled into a star schema using dbt mart models:
 
**Dimension Tables:**
 
| Table | Key Columns |
|---|---|
| dim_restaurant | restaurant_id, restaurant_name, has_online_delivery, has_table_booking, is_delivering_now |
| dim_address | address_id, address, city, country, latitude, longitude |
| dim_cuisine | cuisine_id, cuisine_type |
| dim_price | price_id, currency, price_range |
| dim_rating | rating_id, rating_color, rating_text |
 
**Fact Table:**
 
| Table | Key Columns |
|---|---|
| fact_restaurants | fact_id, restaurant_id (FK), address_id (FK), cuisine_id (FK), price_id (FK), rating_id (FK), avg_cost_for_two, aggregate_rating, votes |
 
## Tech Stack
 
| Tool | Purpose |
|---|---|
| Python | Data normalisation and ingestion scripts |
| PostgreSQL | Data warehouse storage |
| dbt Core | Staging and mart transformations |
| Docker | Containerised PostgreSQL and pgAdmin |
 
## Project Structure
 
```
zomato_dw/
├── src/
│   ├── utils/          ← Python scripts for ingestion and normalisation
│   └── dbt/
│       └── zomato_dw/  ← dbt project folder
│           ├── models/
│           │   ├── staging/    ← Silver layer models
│           │   └── marts/      ← Gold layer models
├── data/
│   └── raw/            ← Source CSV files (not committed)
├── docker-compose.yml
├── requirements.txt
└── README.md
```
 
## How to Run
 
**Step 1 — Set environment variables**
```bash
export POSTGRES_USER="USERNAME"
export POSTGRES_PASSWORD="PASSWORD"
export POSTGRES_DB="DB_NAME"
export PG_ADMIN_EMAIL="YOUR_EMAIL"
export PG_ADMIN_PASSWORD="PASSWORD"
export POSTGRES_URL="postgresql://USERNAME:PASSWORD@localhost:5432/DB_NAME"
```
 
**Step 2 — Create Python environment**
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```
 
**Step 3 — Start Docker**
```bash
docker compose -f src/docker-compose.yml up -d
```
 
**Step 4 — Run ingestion**
```bash
python3 src/main.py
```
 
**Step 5 — Run dbt models**
```bash
cd src/dbt/zomato_dw
dbt run --select staging
dbt run --select marts
dbt run --select queries
```
 
**Step 6 — View output**
 
Open pgAdmin → connect to server → query the mart tables.
 
## Key Insights
 
**Insight 1 — Cuisine Ratings**
Persian and Modern Indian cuisines consistently produce the highest rated restaurants in India. Modern Indian stands out as the top performing mainstream cuisine with 14 restaurants averaging a 4.31 rating.
 
**Insight 2 — City Value**
Allahabad offers the best value for money — strong average rating (3.39) at the lowest average cost (₹512) compared to metro cities. Gurgaon is the worst value — highest average cost (₹854) with only marginally better ratings than cheaper cities.
 
**Insight 3 — Online Delivery Impact**
Online delivery has no meaningful impact on restaurant ratings (3.39 vs 3.39) but restaurants offering delivery receive 18% more votes on average (248 vs 210) — suggesting delivery drives customer engagement and platform visibility rather than food quality perception.
 
## Design Decisions
 
- **Normalised the flat CSV first** — the raw Zomato file was a single denormalised export. Attempting to build dimensions directly from it caused surrogate key explosions during joins. Normalising into sub-entities with generated IDs before loading resolved this.
- **1NF cuisine split** — multi-valued cuisine strings (e.g. "North Indian, Chinese") were split into atomic values, resulting in one row per restaurant + cuisine combination (17,854 rows from 8,652 restaurants).
- **Grain for fact table** — one row per restaurant + cuisine combination was chosen for simplicity. Aggregations use `AVG()` and `COUNT(DISTINCT rest_id)` to account for repeated measures across cuisine rows.
- **Unrated restaurants excluded from analysis** — restaurants with `aggregate_rating = 0` are unrated and excluded using `WHERE aggregate_rating > 0` in analytical queries.
- **Missing cuisines filled with "Unknown"** — 9 restaurants had no cuisine listed. Rather than dropping them, they were assigned "Unknown" to preserve the records and make the data quality decision explicit.

## What I Learned
 
Through this project, I gained practical exposure to several data engineering concepts that were new to me. I learnt how the Medallion Architecture structures data into Bronze, Silver, and Gold layers to improve data quality and organisation throughout the pipeline.
 
I also developed an understanding of database normalisation and how structured relational design helps reduce redundancy and improve consistency — and learnt the hard way that attempting to build dimensions from a denormalised flat file without normalising first causes significant issues during joins.
 
One of the biggest learnings was the Star Schema approach, where fact tables and dimension tables are used to support analytical queries efficiently. I learnt how to write SQL queries using joins between fact and dimension tables to generate real business insights.
 
This project also introduced me to dbt Core, which was completely new to me. I learnt how to configure dbt with PostgreSQL via `profiles.yml`, understand the role of key project files (`dbt_project.yml`, `schema.yml`), and structure transformations into modular SQL models across staging and mart layers.
 
Overall, this project helped me move beyond theoretical concepts and apply modern data engineering practices in a practical environment. It has increased my interest in exploring dbt further and understanding how it integrates with larger data engineering ecosystems such as Apache Spark and cloud platforms.