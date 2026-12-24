USE StudentLoanAnalytics;
GO

/*
============================================================
ANALYSIS 5: Inflation-Adjusted Student Loan Debt

Business Question:
How has the real value of student loan debt per capita
changed after accounting for inflation?

Base Period: December 2025
============================================================
*/

-- 5.1 Calculate inflation-adjusted debt per capita

WITH adjusted AS (
    SELECT
        s.report_year,
        s.debt_per_capita AS nominal_debt,
        e.cpi,

        -- Convert historical debt into 2025 dollars
        s.debt_per_capita * base.cpi
            / NULLIF(e.cpi, 0) AS real_debt

    FROM dbo.StudentLoanData AS s

    INNER JOIN dbo.EconomicIndicators AS e
        ON e.report_year = s.report_year

    CROSS JOIN (
        SELECT cpi
        FROM dbo.EconomicIndicators
        WHERE report_year = 2025
    ) AS base

    WHERE s.state = 'allUS'
        AND s.report_year BETWEEN 2003 AND 2025
)

SELECT
    report_year,
    nominal_debt,
    cpi,

    CAST(
        real_debt AS DECIMAL(12,2)
    ) AS debt_2025_usd

FROM adjusted
ORDER BY report_year DESC;

/*
------------------------------------------------------------
5.2 Cumulative Nominal and Real Debt Growth
------------------------------------------------------------
*/

WITH adjusted AS (
    SELECT
        s.report_year,
        s.debt_per_capita AS nominal_debt,
        e.cpi,

        s.debt_per_capita * base.cpi
            / NULLIF(e.cpi, 0) AS real_debt

    FROM dbo.StudentLoanData AS s

    INNER JOIN dbo.EconomicIndicators AS e
        ON e.report_year = s.report_year

    CROSS JOIN (
        SELECT cpi
        FROM dbo.EconomicIndicators
        WHERE report_year = 2025
    ) AS base

    WHERE s.state = 'allUS'
        AND s.report_year BETWEEN 2003 AND 2025
)

SELECT
    a.report_year AS start_year,
    b.report_year AS end_year,

    -- Nominal debt growth
    CAST(
        100 * (b.nominal_debt - a.nominal_debt)
        / NULLIF(a.nominal_debt, 0)
        AS DECIMAL(9,2)
    ) AS nominal_growth_pct,

    -- Cumulative inflation
    CAST(
        100 * (b.cpi - a.cpi)
        / NULLIF(a.cpi, 0)
        AS DECIMAL(9,2)
    ) AS cumulative_inflation_pct,

    -- Inflation-adjusted debt growth
    CAST(
        100 * (b.real_debt - a.real_debt)
        / NULLIF(a.real_debt, 0)
        AS DECIMAL(9,2)
    ) AS real_growth_pct

FROM adjusted AS a

CROSS JOIN adjusted AS b

WHERE a.report_year IN (2003, 2019, 2024)
    AND b.report_year = 2025

ORDER BY a.report_year;
