-- ============================================================
-- Revenue Engine: Advanced Window Functions Showcase
-- Demonstrates RANK, NTILE, LAG, LEAD, ROW_NUMBER,
-- running totals, and partition-based benchmarking
-- ============================================================

-- --------------------------------------------------------
-- SECTION 1: Spend Ranking & Benchmarking
-- RANK, NTILE, AVG OVER, SUM OVER (running total)
-- --------------------------------------------------------

WITH base AS (
    SELECT
        customerID,
        tenure,
        MonthlyCharges,
        TotalCharges,
        Contract,
        Churn,
        CASE
            WHEN tenure BETWEEN 1  AND 12 THEN 'Cohort 1 (0-12m)'
            WHEN tenure BETWEEN 13 AND 24 THEN 'Cohort 2 (13-24m)'
            WHEN tenure BETWEEN 25 AND 36 THEN 'Cohort 3 (25-36m)'
            WHEN tenure BETWEEN 37 AND 48 THEN 'Cohort 4 (37-48m)'
            WHEN tenure BETWEEN 49 AND 60 THEN 'Cohort 5 (49-60m)'
            ELSE                               'Cohort 6 (60m+)'
        END AS cohort
    FROM raw_telco
),

window_features AS (
    SELECT
        customerID,
        tenure,
        MonthlyCharges,
        TotalCharges,
        Contract,
        Churn,
        cohort,

        -- RANK: customers by spend within their cohort
        -- Tied values get same rank, next rank skips
        RANK() OVER (
            PARTITION BY cohort
            ORDER BY MonthlyCharges DESC
        ) AS spend_rank_in_cohort,

        -- DENSE_RANK: same as RANK but no gaps after ties
        DENSE_RANK() OVER (
            PARTITION BY cohort
            ORDER BY MonthlyCharges DESC
        ) AS spend_dense_rank,

        -- ROW_NUMBER: unique sequential number regardless of ties
        -- Use when you need exactly 1 row per group
        ROW_NUMBER() OVER (
            PARTITION BY cohort
            ORDER BY MonthlyCharges DESC
        ) AS spend_row_number,

        -- NTILE(4): divide all customers into 4 spend quartiles
        -- 1 = top 25% spenders globally, 4 = bottom 25%
        NTILE(4) OVER (
            ORDER BY MonthlyCharges DESC
        ) AS spend_quartile,

        -- AVG OVER: cohort benchmark without collapsing rows
        -- Every customer in same cohort gets same benchmark value
        ROUND(AVG(MonthlyCharges) OVER (
            PARTITION BY cohort
        ), 2) AS cohort_avg_charge,

        -- Individual vs group benchmark in same row
        ROUND(
            MonthlyCharges - AVG(MonthlyCharges) OVER (
                PARTITION BY cohort
            ), 2
        ) AS charge_vs_cohort_avg,

        -- SUM OVER: running revenue total ordered by tenure
        -- ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        -- = sum everything from first row up to current row
        ROUND(SUM(MonthlyCharges) OVER (
            ORDER BY tenure
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2) AS running_revenue_by_tenure

    FROM base
)

SELECT *
FROM window_features
ORDER BY cohort, spend_rank_in_cohort
LIMIT 50;


-- --------------------------------------------------------
-- SECTION 2: LAG & LEAD — Charge Progression Analysis
-- Looks at previous and next customer values within
-- same contract type ordered by tenure
-- --------------------------------------------------------

WITH lag_lead_analysis AS (
    SELECT
        customerID,
        tenure,
        MonthlyCharges,
        Contract,
        Churn,

        -- LAG: previous customer's charge within same contract
        -- NULL for the first row in each partition
        LAG(MonthlyCharges) OVER (
            PARTITION BY Contract
            ORDER BY tenure
        ) AS prev_tenure_charge,

        -- LEAD: next customer's charge within same contract
        -- NULL for the last row in each partition
        LEAD(MonthlyCharges) OVER (
            PARTITION BY Contract
            ORDER BY tenure
        ) AS next_tenure_charge,

        -- Charge delta: difference from previous customer
        -- Positive = this customer pays more than previous
        -- Negative = this customer pays less
        ROUND(
            MonthlyCharges - LAG(MonthlyCharges) OVER (
                PARTITION BY Contract
                ORDER BY tenure
            ), 2
        ) AS charge_delta,

        -- ROW_NUMBER within contract type
        -- Use case: get most recent/longest customer per contract
        ROW_NUMBER() OVER (
            PARTITION BY Contract
            ORDER BY tenure DESC
        ) AS tenure_rank_in_contract

    FROM raw_telco
)

SELECT *
FROM lag_lead_analysis
WHERE Contract = 'Month-to-month'
ORDER BY tenure DESC
LIMIT 20;