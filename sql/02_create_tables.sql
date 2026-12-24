-- Switch to our project database
USE StudentLoanAnalytics;
GO

-- Create student loan table
IF OBJECT_ID('dbo.StudentLoanData', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.StudentLoanData (
        state VARCHAR(5) NOT NULL,
        report_year SMALLINT NOT NULL,
        debt_per_capita DECIMAL(12,2) NULL,
        delinquency_rate DECIMAL(8,6) NULL,

        CONSTRAINT PK_StudentLoanData
            PRIMARY KEY (state, report_year),

        CONSTRAINT CHK_DebtPerCapita
            CHECK (debt_per_capita >= 0),

        CONSTRAINT CHK_DelinquencyRate
            CHECK (delinquency_rate BETWEEN 0 AND 1)
    );
END;
GO

-- Create economic indicators table
IF OBJECT_ID('dbo.EconomicIndicators', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.EconomicIndicators (
        report_year SMALLINT NOT NULL,
        unemployment_rate DECIMAL(8,6) NOT NULL,
        cpi DECIMAL(10,3) NOT NULL,
        inflation_rate DECIMAL(10,8) NOT NULL,

        CONSTRAINT PK_EconomicIndicators
            PRIMARY KEY (report_year),

        CONSTRAINT CHK_UnemploymentRate
            CHECK (unemployment_rate BETWEEN 0 AND 1),

        CONSTRAINT CHK_CPI
            CHECK (cpi > 0)
    );
END;
GO