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


-- =============================================================
-- Q16: Reusable view — churn summary by contract x internet service (CTE-based)
--
-- Built with a CTE (segment_stats) so the raw aggregation is computed once and
-- the churn-rate percentage is derived from it in a separate, readable step,
-- rather than repeating the FILTER/COUNT logic inline. Saved as a view so
-- Power BI (Phase 5) and later notebooks can query it directly instead of
-- re-deriving this aggregation every time.
-- =============================================================
DROP VIEW IF EXISTS v_segment_churn_summary;

CREATE VIEW v_segment_churn_summary AS
WITH segment_stats AS (
    SELECT
        contract,
        internet_service,
        COUNT(*) AS total_customers,
        COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
        ROUND(SUM(monthly_charges) FILTER (WHERE churn = 'Yes'), 2) AS monthly_revenue_at_risk
    FROM customers_clean
    GROUP BY contract, internet_service
)
SELECT
    contract,
    internet_service,
    total_customers,
    churned_customers,
    ROUND(100.0 * churned_customers / total_customers, 2) AS churn_rate_pct,
    monthly_revenue_at_risk
FROM segment_stats;

-- Example usage:
SELECT * FROM v_segment_churn_summary ORDER BY churn_rate_pct DESC LIMIT 5;


-- =============================================================
-- Q17: Window functions — rank segments by churn rate, and find the minimum
-- set of segments that account for the majority of revenue at risk.
-- Result: Month-to-month + Fiber optic ranks #1 by churn rate (54.61%) AND
-- alone accounts for 72.22% of all monthly revenue at risk across every
-- contract x internet-service segment — a single, clearly targetable segment
-- driving nearly three-quarters of the financial exposure.
-- =============================================================
WITH segment_risk AS (
    SELECT contract, internet_service, churn_rate_pct, monthly_revenue_at_risk
    FROM v_segment_churn_summary
    WHERE total_customers >= 30
)
SELECT
    contract,
    internet_service,
    churn_rate_pct,
    monthly_revenue_at_risk,
    RANK() OVER (ORDER BY churn_rate_pct DESC) AS churn_rate_rank,
    ROUND(100.0 * SUM(monthly_revenue_at_risk) OVER (
            ORDER BY monthly_revenue_at_risk DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) / SUM(monthly_revenue_at_risk) OVER (), 2) AS cumulative_pct_of_revenue_at_risk
FROM segment_risk
ORDER BY monthly_revenue_at_risk DESC;


-- =============================================================
-- Q18: Distribution — how are customers spread across MonthlyCharges bands,
-- and does churn rate climb with price?
-- Result: churn rate rises steadily from 8.97% in the cheapest band
-- ($18.25-$19.95) to 36.91% in the $80-$99.95 band, only dipping slightly in
-- the most expensive band — pricing pressure compounds the contract/internet
-- risk factors above rather than acting as an independent driver.
-- =============================================================
SELECT
    WIDTH_BUCKET(monthly_charges, 0, 120, 6) AS charge_bucket,
    MIN(monthly_charges) AS bucket_min,
    MAX(monthly_charges) AS bucket_max,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes') / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY charge_bucket
ORDER BY charge_bucket;


-- =============================================================
-- EXECUTIVE SUMMARY
-- =============================================================
-- Who's churning:
--   26.54% overall churn (1,869 / 7,043 customers). Churn is concentrated in
--   month-to-month contracts (42.71%, vs 11.27% one-year and 2.83% two-year),
--   fiber optic internet subscribers (41.89%), electronic-check payers
--   (45.29%), and customers in their first 6 months of tenure (52.94%).
--
-- Why they're churning:
--   Contract flexibility, not price alone, is the dominant driver — but price
--   compounds it: churn climbs from 8.97% to 36.91% as MonthlyCharges rises
--   (Q18), and the single riskiest segment, month-to-month + fiber optic,
--   churns at 54.61%. Within that segment, missing tech support is a further
--   red flag: fiber + no tech support churns at 49.37% and represents
--   $94,900.80/month at risk on its own (Q13).
--
-- What it's costing:
--   $139,130.85 in monthly recurring revenue is already lost to churned
--   customers (Q7). Critically, one segment — month-to-month + fiber optic —
--   accounts for 72.22% of all revenue at risk across every contract x
--   internet-service combination (Q17), meaning remediation can be tightly
--   targeted rather than spread thin across the whole base.
--
-- Recommendations:
--   1. Prioritize a retention offer (discounted term pricing or a free
--      tech-support trial) for month-to-month + fiber optic customers —
--      the highest-churn, highest-revenue-at-risk segment by a wide margin.
--   2. Bundle tech support into fiber optic plans by default, or promote it
--      aggressively at signup — the fiber + no-tech-support combination alone
--      represents ~$95K/month of exposure.
--   3. Target retention outreach at the 0-6 month tenure window (52.94%
--      churn) with an onboarding/check-in program, since risk is heavily
--      front-loaded and early intervention has the largest addressable pool.
--
-- Open question for Phase 3 (statistical analysis):
--   The add-on-services relationship (Q11) is non-monotonic — churn rises
--   from 21.41% (0 add-ons) to 45.76% (1 add-on) before falling steadily to
--   5.28% (6 add-ons). This needs a proper significance test rather than a
--   surface read, since it doesn't fit a simple "more add-ons = safer" story.
