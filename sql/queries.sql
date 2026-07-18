-- Phase 2: SQL Exploration
-- Business-question queries against customers_clean (schema: sql/schema.sql).
-- Each query is preceded by the business question it answers and, where useful,
-- the result observed when run against the full 7,043-row dataset.

-- =============================================================
-- Q1: What is the overall churn rate?
-- Result: 1,869 / 7,043 customers churned = 26.54%
-- =============================================================
SELECT
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    COUNT(*) AS total_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean;


-- =============================================================
-- Q2: How does churn rate vary by contract type?
-- Result: Month-to-month 42.71% vs One year 11.27% vs Two year 2.83%.
-- Contract type is the strongest single driver of churn in this dataset.
-- =============================================================
SELECT
    contract,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY contract
ORDER BY churn_rate_pct DESC;


-- =============================================================
-- Q3: How does churn rate vary by payment method?
-- Result: Electronic check 45.29% churn vs 15-19% for the other three methods.
-- =============================================================
SELECT
    payment_method,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY payment_method
ORDER BY churn_rate_pct DESC;


-- =============================================================
-- Q4: How does churn rate vary by internet service type?
-- Result: Fiber optic 41.89% vs DSL 18.96% vs No internet 7.40%.
-- =============================================================
SELECT
    internet_service,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY internet_service
ORDER BY churn_rate_pct DESC;


-- =============================================================
-- Q5: How does churn rate change across tenure buckets?
-- Result: 0-6mo 52.94% -> 6-12mo 35.89% -> 12-24mo 28.71% -> 24mo+ 14.04%.
-- Churn risk is heavily front-loaded in the customer lifecycle.
-- =============================================================
SELECT
    CASE
        WHEN tenure <= 6 THEN '0-6mo'
        WHEN tenure <= 12 THEN '6-12mo'
        WHEN tenure <= 24 THEN '12-24mo'
        ELSE '24mo+'
    END AS tenure_bucket,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY tenure_bucket
ORDER BY MIN(tenure);


-- =============================================================
-- Q6: Do churned customers differ from retained customers in tenure and billing?
-- Result: Churned avg tenure 18.0mo vs 37.6mo retained; churned pay more per
-- month on average ($74.44 vs $61.27) despite lower total lifetime spend.
-- =============================================================
SELECT
    churn,
    ROUND(AVG(tenure), 1) AS avg_tenure_months,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges,
    ROUND(AVG(total_charges), 2) AS avg_total_charges
FROM customers_clean
GROUP BY churn;


-- =============================================================
-- Q7: How much monthly recurring revenue is lost to churned customers?
-- Result: $139,130.85/month across 1,869 churned customers.
-- =============================================================
SELECT
    ROUND(SUM(monthly_charges), 2) AS monthly_revenue_lost,
    COUNT(*) AS churned_customers
FROM customers_clean
WHERE churn = 'Yes';


-- =============================================================
-- Q8: Do senior citizens churn at a different rate than non-seniors?
-- Result: Seniors 41.68% vs Non-seniors 23.61% — nearly double.
-- =============================================================
SELECT
    CASE WHEN senior_citizen = 1 THEN 'Senior' ELSE 'Non-senior' END AS customer_group,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY customer_group
ORDER BY churn_rate_pct DESC;


-- =============================================================
-- Q9: Does paperless billing correlate with churn?
-- Result: Paperless 33.57% vs Non-paperless 16.33%.
-- =============================================================
SELECT
    paperless_billing,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY paperless_billing
ORDER BY churn_rate_pct DESC;


-- =============================================================
-- Q10: Which contract x internet-service combinations have the highest churn?
-- (Segments with fewer than 30 customers are excluded as too small to be reliable.)
-- Result: Month-to-month + Fiber optic is worst at 54.61% (2,128 customers);
-- Two year + No internet is best at 0.78%.
-- =============================================================
SELECT
    contract,
    internet_service,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY contract, internet_service
HAVING COUNT(*) >= 30
ORDER BY churn_rate_pct DESC
LIMIT 10;


-- =============================================================
-- Q11: Does the number of add-on services (security, backup, protection,
-- tech support, streaming TV/movies) affect churn rate?
-- Result: non-monotonic — 0 add-ons churns at 21.41%, but customers with just
-- 1 add-on churn MORE (45.76%), then churn falls steadily as add-ons increase,
-- bottoming out at 5.28% for customers with all 6. Worth flagging for Phase 3
-- statistical testing rather than assuming a simple "more add-ons = safer" story.
-- =============================================================
SELECT
    (CASE WHEN online_security = 'Yes' THEN 1 ELSE 0 END
   + CASE WHEN online_backup = 'Yes' THEN 1 ELSE 0 END
   + CASE WHEN device_protection = 'Yes' THEN 1 ELSE 0 END
   + CASE WHEN tech_support = 'Yes' THEN 1 ELSE 0 END
   + CASE WHEN streaming_tv = 'Yes' THEN 1 ELSE 0 END
   + CASE WHEN streaming_movies = 'Yes' THEN 1 ELSE 0 END) AS num_addon_services,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY num_addon_services
ORDER BY num_addon_services;


-- =============================================================
-- Q12: Which contract x payment-method segments carry the most revenue at risk?
-- Result: Month-to-month + Electronic check is the single largest exposure —
-- 994 churned customers, $77,315.60/month at risk (>55% of all revenue lost to churn).
-- =============================================================
SELECT
    contract,
    payment_method,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(SUM(monthly_charges) FILTER (WHERE churn = 'Yes'), 2) AS monthly_revenue_at_risk
FROM customers_clean
GROUP BY contract, payment_method
ORDER BY monthly_revenue_at_risk DESC
LIMIT 5;


-- =============================================================
-- Q13: How risky is the specific "Fiber optic + no tech support" combination?
-- Result: 49.37% churn rate across 2,230 customers, $94,900.80/month at risk —
-- a strong candidate for a targeted tech-support upsell/retention campaign.
-- =============================================================
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(monthly_charges) FILTER (WHERE churn = 'Yes'), 2) AS monthly_revenue_at_risk
FROM customers_clean
WHERE internet_service = 'Fiber optic' AND tech_support = 'No';


-- =============================================================
-- Q14: How is the customer base distributed across contract types?
-- Result: 55.02% Month-to-month, 24.07% Two year, 20.91% One year — the
-- highest-churn segment (Q2) is also the largest segment by customer count.
-- =============================================================
SELECT
    contract,
    COUNT(*) AS total_customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers
FROM customers_clean
GROUP BY contract
ORDER BY total_customers DESC;


-- =============================================================
-- Q15: How is revenue-at-risk distributed across tenure buckets?
-- Result: 0-6mo ($49,896.10) and 24mo+ ($47,094.95) carry similar total dollar
-- exposure despite very different churn rates (Q5) — the 24mo+ bucket is much
-- larger in absolute customer count, so its lower churn rate still adds up to
-- comparable revenue risk.
-- =============================================================
SELECT
    CASE
        WHEN tenure <= 6 THEN '0-6mo'
        WHEN tenure <= 12 THEN '6-12mo'
        WHEN tenure <= 24 THEN '12-24mo'
        ELSE '24mo+'
    END AS tenure_bucket,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(SUM(monthly_charges) FILTER (WHERE churn = 'Yes'), 2) AS monthly_revenue_at_risk
FROM customers_clean
GROUP BY tenure_bucket
ORDER BY MIN(tenure);
