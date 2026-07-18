# Customer Churn Diagnosis & Revenue Recovery Analysis

## Problem Statement
A telecom subscription company is losing customers and wants to know: who is churning,
why they're churning, and what to do about it. This project diagnoses churn drivers using
SQL and Python, quantifies revenue at risk, and presents findings in an interactive Power BI
dashboard with actionable recommendations — not a prediction model, but a business-ready
diagnostic.

## Dataset
[Telco Customer Churn](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) — 7,043 customers, 21 columns
(demographics, account info, subscribed services, billing, and churn status).

## Approach
1. **Clean** — fix `TotalCharges` typing, handle blanks, standardize category labels
2. **Load** — push cleaned data into PostgreSQL (`customers_clean` table)
3. **Explore** — SQL queries answering first-pass business questions
4. **Analyze** — chi-square/t-tests, CLV, revenue-at-risk by segment
5. **Score** — logistic regression for feature ranking → interpretable risk table
6. **Visualize** — 3-page Power BI dashboard
7. **Recommend** — 1-page executive summary with quantified impact

## Key Findings
_To be filled in after analysis is complete._

## Folder Structure
- `data/raw/`, `data/cleaned/` — source and cleaned CSVs
- `sql/` — schema and business-question queries
- `notebooks/` — cleaning, EDA/stats, risk scoring
- `dashboard/` — Power BI file and screenshots
- `reports/` — cleaning notes and executive summary

## Setup
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Postgres (already created locally via Homebrew)
createdb churn_analysis
```
