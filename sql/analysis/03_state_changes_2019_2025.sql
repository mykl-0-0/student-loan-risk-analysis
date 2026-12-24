USE StudentLoanAnalytics;
GO

/*
============================================================
ANALYSIS 3: Pre-Pandemic vs. Post-Pandemic Performance

Business Question:
How have student loan delinquency rates changed between
2019 and 2025 across the United States?
============================================================
*/

-- 3.1 State-level delinquency comparison

WITH changes AS (
    SELECT
        a.state,

        100 * a.delinquency_rate AS pct_2019,

        100 * b.delinquency_rate AS pct_2025,

        100 * (
            b.delinquency_rate - a.delinquency_rate
        ) AS change_pp

    FROM dbo.StudentLoanData AS a

    INNER JOIN dbo.StudentLoanData AS b
        ON a.state = b.state

    WHERE a.report_year = 2019
        AND b.report_year = 2025
        AND a.state NOT IN ('allUS', 'DC', 'PR')
)

SELECT
    state,

    CAST(pct_2019 AS DECIMAL(6,2)) AS delinquency_2019,

    CAST(pct_2025 AS DECIMAL(6,2)) AS delinquency_2025,

    CAST(change_pp AS DECIMAL(6,2)) AS change_pp,

    CASE
        WHEN change_pp > 0 THEN 'Higher'
        WHEN change_pp < 0 THEN 'Lower'
        WHEN change_pp = 0 THEN 'Unchanged'
        ELSE 'Missing'
    END AS direction

FROM changes
ORDER BY change_pp DESC, state;

/*
------------------------------------------------------------
3.2 Summary of State-Level Repayment Changes
------------------------------------------------------------
*/

WITH state_changes AS (
    SELECT
        a.state,

        b.delinquency_rate - a.delinquency_rate
            AS rate_change

    FROM dbo.StudentLoanData AS a

    INNER JOIN dbo.StudentLoanData AS b
        ON a.state = b.state

    WHERE a.report_year = 2019
        AND b.report_year = 2025
        AND a.state NOT IN ('allUS', 'DC', 'PR')
        AND a.delinquency_rate IS NOT NULL
        AND b.delinquency_rate IS NOT NULL
)

SELECT
    COUNT(*) AS total_states,

    -- States with declining delinquency
    SUM(
        CASE WHEN rate_change < 0 THEN 1 ELSE 0 END
    ) AS states_improved,

    -- States with increasing delinquency
    SUM(
        CASE WHEN rate_change > 0 THEN 1 ELSE 0 END
    ) AS states_deteriorated,

    -- States with unchanged delinquency
    SUM(
        CASE WHEN rate_change = 0 THEN 1 ELSE 0 END
    ) AS states_unchanged,

    -- Percentage of states showing improvement
    CAST(
        100.0 * SUM(
            CASE WHEN rate_change < 0 THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS pct_states_improved

FROM state_changes;
