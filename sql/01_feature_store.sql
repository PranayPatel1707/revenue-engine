-- ============================================================
-- Revenue Engine: Master Feature Store
-- Builds the complete analytical feature table from raw data
-- Uses: CTEs, Window Functions, CASE WHEN, Business Logic
-- ============================================================

WITH base AS (
    SELECT
        customerID,
        gender,
        SeniorCitizen,
        Partner,
        Dependents,
        tenure,
        PhoneService,
        MultipleLines,
        InternetService,
        OnlineSecurity,
        OnlineBackup,
        DeviceProtection,
        TechSupport,
        StreamingTV,
        StreamingMovies,
        Contract,
        PaperlessBilling,
        PaymentMethod,
        MonthlyCharges,
        TotalCharges,
        Churn,

        -- Tenure segment
        CASE
            WHEN tenure BETWEEN 1  AND 12 THEN 'Cohort 1 (0-12m)'
            WHEN tenure BETWEEN 13 AND 24 THEN 'Cohort 2 (13-24m)'
            WHEN tenure BETWEEN 25 AND 36 THEN 'Cohort 3 (25-36m)'
            WHEN tenure BETWEEN 37 AND 48 THEN 'Cohort 4 (37-48m)'
            WHEN tenure BETWEEN 49 AND 60 THEN 'Cohort 5 (49-60m)'
            ELSE                               'Cohort 6 (60m+)'
        END AS cohort,

        -- Charge tier
        CASE
            WHEN MonthlyCharges < 35 THEN 'Low'
            WHEN MonthlyCharges < 65 THEN 'Medium'
            WHEN MonthlyCharges < 85 THEN 'High'
            ELSE                         'Premium'
        END AS charge_tier,

        -- Contract risk score
        CASE Contract
            WHEN 'Month-to-month' THEN 3
            WHEN 'One year'       THEN 2
            WHEN 'Two year'       THEN 1
        END AS contract_risk_score,

        -- Simple CLV
        ROUND(MonthlyCharges * (72 - tenure), 2) AS simple_clv,

        -- Annual revenue at risk per customer
        ROUND(MonthlyCharges * 12, 2) AS annual_revenue_at_risk

    FROM raw_telco
),

window_layer AS (
    SELECT
        *,

        -- Spend rank within cohort
        RANK() OVER (
            PARTITION BY cohort
            ORDER BY MonthlyCharges DESC
        ) AS spend_rank_in_cohort,

        -- Global spend quartile
        NTILE(4) OVER (
            ORDER BY MonthlyCharges DESC
        ) AS spend_quartile,

        -- Cohort average monthly charge
        ROUND(AVG(MonthlyCharges) OVER (
            PARTITION BY cohort
        ), 2) AS cohort_avg_charge,

        -- Charge vs cohort average
        ROUND(
            MonthlyCharges - AVG(MonthlyCharges) OVER (
                PARTITION BY cohort
            ), 2
        ) AS charge_vs_cohort_avg,

        -- Tenure rank within contract type
        RANK() OVER (
            PARTITION BY Contract
            ORDER BY tenure DESC
        ) AS tenure_rank_in_contract,

        -- Cohort size
        COUNT(*) OVER (
            PARTITION BY cohort
        ) AS cohort_size

    FROM base
)

SELECT *
FROM window_layer
ORDER BY simple_clv DESC;