USE StudentLoanAnalytics;
GO

/*
============================================================
ANALYSIS 2: Geographic Risk Assessment

Business Question:
Which states have the highest student loan delinquency
rates relative to the national benchmark?
============================================================
*/

-- 2.1 Rank states by delinquency rate

SELECT
    RANK() OVER (
        ORDER BY delinquency_rate DESC
    ) AS state_rank,

    state,
    report_year,
    debt_per_capita,

    CAST(
        delinquency_rate * 100 AS DECIMAL(6,2)
    ) AS delinquency_pct

FROM dbo.StudentLoanData
WHERE report_year = 2025
    AND state NOT IN ('allUS', 'DC', 'PR')
    AND delinquency_rate IS NOT NULL

ORDER BY state_rank, state;

/*
------------------------------------------------------------
2.2 State Delinquency vs. National Benchmark
------------------------------------------------------------
*/

WITH benchmark AS (
    SELECT
        report_year,
        delinquency_rate AS us_rate
    FROM dbo.StudentLoanData
    WHERE state = 'allUS'
)

SELECT
    RANK() OVER (
        ORDER BY s.delinquency_rate DESC
    ) AS state_rank,

    s.state,
    s.debt_per_capita,

    -- State delinquency rate
    CAST(
        100 * s.delinquency_rate AS DECIMAL(6,2)
    ) AS state_pct,

    -- National delinquency rate
    CAST(
        100 * b.us_rate AS DECIMAL(6,2)
    ) AS us_pct,

    -- Difference from national benchmark
    CAST(
        100 * (s.delinquency_rate - b.us_rate)
        AS DECIMAL(6,2)
    ) AS gap_pp,

    -- Count states exceeding national benchmark
    SUM(
        CASE
            WHEN s.delinquency_rate > b.us_rate THEN 1
            ELSE 0
        END
    ) OVER () AS states_above_us

FROM dbo.StudentLoanData AS s

INNER JOIN benchmark AS b
    ON s.report_year = b.report_year

WHERE s.report_year = 2025
    AND s.state NOT IN ('DC', 'PR', 'allUS')
    AND s.delinquency_rate IS NOT NULL

ORDER BY state_rank, s.state;
