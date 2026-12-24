-- Create the database if it does not already exist
IF DB_ID('StudentLoanAnalytics') IS NULL
BEGIN
    CREATE DATABASE StudentLoanAnalytics;
END;
GO


-- Switch to our project database
USE StudentLoanAnalytics;
Go 

-- Verify the current database
SELECT DB_NAME() AS CurrentDatabase;