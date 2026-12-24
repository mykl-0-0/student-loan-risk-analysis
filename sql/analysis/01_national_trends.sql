USE StudentLoanAnalytics;
GO

/*
============================================================
ANALYSIS 1: National Student Loan Performance

Business Question:
How have student loan balances per capita and delinquency
rates changed over time?
============================================================
*/

SELECT
    report_year,
    debt_per_capita,
    CAST(delinquency_rate * 100 AS DECIMAL(8,2))
        AS delinquency_pct
FROM dbo.StudentLoanData
WHERE state = 'allUS'
ORDER BY report_year DESC;

/*
------------------------------------------------------------
1.1 Year-over-Year Portfolio Performance
------------------------------------------------------------
*/

WITH national_trend AS (
    SELECT
        report_year,
        debt_per_capita,
        delinquency_rate,

        LAG(debt_per_capita) OVER (
            ORDER BY report_year
        ) AS prior_debt,

        LAG(delinquency_rate) OVER (
            ORDER BY report_year
        ) AS prior_rate

    FROM dbo.StudentLoanData
    WHERE state = 'allUS'
)

SELECT
    report_year,
    debt_per_capita,

    -- Year-over-year debt growth
    CAST(
        100.0 * (debt_per_capita - prior_debt)
        / NULLIF(prior_debt, 0)
        AS DECIMAL(8,2)
    ) AS debt_growth_pct,

    -- Current delinquency percentage
    CAST(
        100.0 * delinquency_rate
        AS DECIMAL(8,2)
    ) AS delinquency_pct,

    -- Annual change in delinquency (percentage points)
    CAST(
        100.0 * (delinquency_rate - prior_rate)
        AS DECIMAL(8,2)
    ) AS change_pp

FROM national_trend
ORDER BY report_year DESC;
