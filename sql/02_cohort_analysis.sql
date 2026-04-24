-- ============================================================
-- Revenue Engine: Cohort Revenue Risk Analysis
-- Segments customers into acquisition cohorts and calculates
-- churn rate, CLV, and annual revenue at risk per cohort
-- Uses: Multi-CTE pipeline, aggregations, RANK window function
-- ============================================================

WITH cohort_base AS (
    SELECT
        customerID,
        tenure,
        Churn,
        MonthlyCharges,
        TotalCharges,
        Contract,

        -- Assign customer to acquisition cohort based on tenure
        CASE
            WHEN tenure BETWEEN 1  AND 12 THEN 'Cohort 1 (0-12m)'
            WHEN tenure BETWEEN 13 AND 24 THEN 'Cohort 2 (13-24m)'
            WHEN tenure BETWEEN 25 AND 36 THEN 'Cohort 3 (25-36m)'
            WHEN tenure BETWEEN 37 AND 48 THEN 'Cohort 4 (37-48m)'
            WHEN tenure BETWEEN 49 AND 60 THEN 'Cohort 5 (49-60m)'
            ELSE                               'Cohort 6 (60m+)'
        END AS cohort,

        -- Simple CLV: estimated future value based on remaining tenure
        -- Assumes max tenure of 72 months
        ROUND(MonthlyCharges * (72 - tenure), 2) AS simple_clv

    FROM raw_telco
),

cohort_summary AS (
    SELECT
        cohort,
        Contract,
        COUNT(*)                                         AS total_customers,
        SUM(Churn)                                       AS churned,
        COUNT(*) - SUM(Churn)                            AS retained,
        ROUND(AVG(Churn) * 100, 1)                       AS churn_rate_pct,
        ROUND(100 - AVG(Churn) * 100, 1)                 AS retention_rate_pct,
        ROUND(AVG(MonthlyCharges), 2)                    AS avg_monthly_charge,
        ROUND(AVG(simple_clv), 2)                        AS avg_clv,

        -- Revenue at risk = churned customers x avg monthly charge x 12 months
        ROUND(SUM(Churn) * AVG(MonthlyCharges) * 12, 2) AS annual_revenue_at_risk

    FROM cohort_base
    GROUP BY cohort, Contract
),

-- Add ranking within each cohort by revenue at risk
final AS (
    SELECT *,
        RANK() OVER (
            PARTITION BY cohort
            ORDER BY annual_revenue_at_risk DESC
        ) AS risk_rank_in_cohort
    FROM cohort_summary
)

SELECT *
FROM final
ORDER BY cohort, risk_rank_in_cohort;