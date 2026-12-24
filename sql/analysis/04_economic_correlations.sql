USE StudentLoanAnalytics;
GO

/*
============================================================
ANALYSIS 4: Economic Conditions and Repayment Risk

Business Question:
How are unemployment and inflation associated with
national student loan delinquency rates?
============================================================
*/

-- 4.1 Combine national student loan and economic data

SELECT
    s.report_year,
    s.debt_per_capita,

    CAST(
        s.delinquency_rate * 100
        AS DECIMAL(6,2)
    ) AS delinquency_pct,

    CAST(
        e.unemployment_rate * 100
        AS DECIMAL(6,2)
    ) AS unemployment_pct,

    CAST(
        e.inflation_rate * 100
        AS DECIMAL(6,2)
    ) AS inflation_pct,

    e.cpi

FROM dbo.StudentLoanData AS s

INNER JOIN dbo.EconomicIndicators AS e
    ON s.report_year = e.report_year

WHERE s.state = 'allUS'

ORDER BY s.report_year DESC;

/*
------------------------------------------------------------
4.2 Pearson Correlation and Sensitivity Analysis

Compare economic relationships across the full reporting
period and the pre-pandemic period.
------------------------------------------------------------
*/

WITH annual AS (
    SELECT
        l.report_year,

        CAST(
            l.delinquency_rate AS FLOAT
        ) AS y,

        e.unemployment_rate,
        e.inflation_rate

    FROM dbo.StudentLoanData AS l

    INNER JOIN dbo.EconomicIndicators AS e
        ON l.report_year = e.report_year

    WHERE l.state = 'allUS'
),

pairs AS (
    SELECT
        p.period,
        v.indicator,
        CAST(v.rate AS FLOAT) AS x,
        a.y

    FROM annual AS a

    CROSS JOIN (
        VALUES
            ('2003-2019', 2019),
            ('2003-2025', 2025)
    ) AS p(period, last_year)

    CROSS APPLY (
        VALUES
            ('Unemployment', a.unemployment_rate),
            ('Inflation', a.inflation_rate)
    ) AS v(indicator, rate)

    WHERE a.report_year BETWEEN 2003 AND p.last_year
        AND v.rate IS NOT NULL
        AND a.y IS NOT NULL
)

SELECT
    period,
    indicator,
    COUNT(*) AS years_used,

    CAST(
        (AVG(x * y) - AVG(x) * AVG(y))
        /
        NULLIF(STDEVP(x) * STDEVP(y), 0)
        AS DECIMAL(6,3)
    ) AS pearson_r

FROM pairs

GROUP BY
    period,
    indicator

ORDER BY
    indicator,
    period;
