# U.S. Student Loan Debt & Delinquency Analysis

**How did student loan delinquency in 2025 compare with the year before and with 2019?** Nationally, 8.25% of outstanding student loan balances were at least 90 days past due or in default in Q4 2025. That was **7.72 percentage points above 2024** and **2.83 points below 2019**. Across the 50 states, 48 had lower rates than in 2019. Montana and Wyoming were the exceptions.

[Download the Power BI report](powerbi/Student_Loan_Analytics.pbix) · [Explore the Python notebook](notebooks/01_data_exploration.ipynb) · [Read the SQL analyses](sql/analysis/)

![National delinquency fell from 11.08% in 2019 to 0.53% in 2024 before rising to 8.25% in 2025. Mississippi led the states at 13.38%.](docs/delinquency.png)

Section 4.1 of the [notebook](notebooks/01_data_exploration.ipynb) recreates this chart from the merged data with Matplotlib.

**Why the baseline matters.** The [return of federal student loan delinquency reporting](https://www.newyorkfed.org/newsevents/news/research/2025/20250513) complicates comparisons with 2020–2024. The 2019 comparison gives a pre-pandemic reference point. The data alone cannot tell us how much of the 2025 increase came from changes in reporting or repayment behavior.

## Explore the Power BI report

Download the PBIX and open it in Power BI Desktop. The saved report includes imported data. You only need SQL Server to refresh it.

| Page | What to explore |
| --- | --- |
| Executive Overview | Select 2025 and then 2019. Compare national debt per capita, delinquency and year-over-year changes alongside unemployment and inflation. |
| Geographic Risk | Compare the map with the ten highest state delinquency rates. The legend runs from lower to higher rates within the selected year. Hover over a state for debt per capita. |
| Economic Analysis | Use the two cards to check December unemployment and annual inflation for the selected year, then see how adjusting for inflation changes the debt trend. |

**Reading the two debt lines.** The teal line shows the amount reported each year (nominal debt). The slate blue line expresses each amount in December 2025 purchasing power (real debt). For example, $5,510 in 2019 had about the same purchasing power as $6,946 in 2025. Both lines meet at $5,460 in 2025 because that is the reference year. The adjustment uses consumer prices and does not measure affordability relative to income.

The separate Data Validation page provides a year-by-year check against SQL results.

## Findings and supporting queries

| Question | Result |
| --- | --- |
| [How did balances change in 2025?](sql/analysis/01_national_trends.sql) | National debt per capita fell from $5,560 to $5,460, down 1.80%. |
| [Where was delinquency highest?](sql/analysis/02_state_rankings.sql) | 21 states exceeded the national rate. Mississippi led at 13.38%, 5.13 percentage points above the U.S. rate. |
| [Which states changed since 2019?](sql/analysis/03_state_changes_2019_2025.sql) | Rates fell in 48 states and rose in two. |
| [Did unemployment and delinquency move together?](sql/analysis/04_economic_correlations.sql) | Pearson’s r shifted from −0.114 for 2003–2019 to +0.301 for 2003–2025. The relationship depends on the time window. Neither estimate establishes causation. |
| [How did inflation affect the comparison?](sql/analysis/05_inflation_adjusted_debt.sql) | Debt per capita fell only $50 from 2019 to 2025 in nominal terms. In December 2025 dollars, it fell 21.39%. |

## Data and methods

- **Python and pandas** reshape two Q4 worksheets from the [New York Fed Consumer Credit Panel / Equifax](https://www.newyorkfed.org/microeconomics/databank) into 1,219 region-year records. The nine missing Puerto Rico observations for 2017–2025 remain null.
- **SQL Server** stores the loan records and 23 annual economic observations in separate tables. Primary keys enforce uniqueness. The queries use joins, CTEs and window functions to calculate rankings, benchmark gaps and annual changes.
- **Power BI and DAX** connect the tables by report year. National measures use the published `allUS` series. The SQL rankings and Geographic Risk page cover the 50 states, excluding D.C., Puerto Rico and the national aggregate.
- **Economic indicators** use December [unemployment](https://fred.stlouisfed.org/series/UNRATE) and [CPI](https://fred.stlouisfed.org/series/CPIAUCSL) from FRED. Inflation is the percentage change in CPI since the previous December.

Delinquency measures the share of outstanding dollars, so 8.25% does not mean 8.25% of borrowers. These public aggregates cannot identify individual default risk or evaluate a particular servicer.

## Reproduce the analysis

The original setup used Python 3.13, SQL Server Express, Microsoft ODBC Driver 17 for SQL Server and Windows authentication on `.\SQLEXPRESS`. Use a Jupyter-compatible editor and a SQL Server query editor.

1. From the project root, run the following in PowerShell.

   ```powershell
   python -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
   .\.venv\Scripts\python.exe download.py
   ```

2. Confirm `data/raw/` contains `area_report_by_year.xlsx`, `UNRATE.csv` and `CPIAUCSL.csv`. The separate quarterly workbook is unused. Live sources can change. The published results cover Q4 2003 through Q4 2025.
3. Run [create database](sql/01_create_database.sql) and [create tables](sql/02_create_tables.sql) in order.
4. Open the [notebook](notebooks/01_data_exploration.ipynb) with the virtual environment as the kernel and `notebooks/` as the working directory. Adjust the connection in section 6 if needed. **Run the insert cell only when both tables are empty.** For an existing load, skip section 6.
5. Run [validation](sql/03_data_validation.sql). Expect 1,219 loan rows, 53 geographic entries, 23 economic rows and nine rows with missing loan values. Each analysis above can then run independently.
6. To refresh the report, point the Power BI data source to the same SQL Server instance and the `StudentLoanAnalytics` database. Check the 2025 cards against $5,460 and 8.25%.
