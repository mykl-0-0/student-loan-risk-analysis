USE StudentLoanAnalytics;
GO

-- Verify record counts
SELECT
    'StudentLoanData' AS table_name,
    COUNT(*) AS total_records
FROM dbo.StudentLoanData

UNION ALL

SELECT
    'EconomicIndicators',
    COUNT(*)
FROM dbo.EconomicIndicators;


-- Preview student loan data
SELECT TOP 10 *
FROM dbo.StudentLoanData
ORDER BY report_year DESC, state;

-- Preview economic indicators
SELECT TOP 10 *
FROM dbo.EconomicIndicators
ORDER BY report_year DESC;

-- Verify missing observations
SELECT *
FROM dbo.StudentLoanData
WHERE debt_per_capita IS NULL
   OR delinquency_rate IS NULL;

-- Verify reporting periods
SELECT
    MIN(report_year) AS earliest_year,
    MAX(report_year) AS latest_year,
    COUNT(DISTINCT state) AS geographic_entries
FROM dbo.StudentLoanData;