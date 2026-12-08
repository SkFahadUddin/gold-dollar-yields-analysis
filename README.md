# Gold, the US Dollar, and Treasury Yields

An analysis of how daily gold returns move with the US Dollar Index and the 10-year Treasury yield, built with SQL, Python, and Tableau Public.

Live dashboard: public.tableau.com/app/profile/zackk.y/viz/GoldtheUSDollarandTreasuryYields/Dashboard

## Question

How strongly does gold move with the US dollar and with 10-year Treasury yields, does the link stay stable over time, and does it change on volatile days?

Sub-questions:
1. How strong is the correlation between daily gold returns and each of the other two series?
2. Does the rolling correlation stay stable, or does it change across years?
3. Does the link look different on volatile days than on calm days?

## Why it matters

Analysts often watch the US dollar and Treasury yields when they discuss gold prices. This project measures how strong the link is in the data and whether it holds over time. It makes no claim about cause.

## Data

| Series | Source | Unit | Date range |
|---|---|---|---|
| Gold (daily) | Yahoo Finance via yfinance, ticker GC=F (gold futures) | US dollars per troy ounce | 2016-01-05 to 2025-12-31 |
| US Dollar Index | Yahoo Finance via yfinance, ticker DX-Y.NYB | index points | 2016-01-05 to 2025-12-31 |
| 10-year Treasury yield | Yahoo Finance via yfinance, ticker ^TNX | percent | 2016-01-05 to 2025-12-31 |

- Merged rows: 2,503
- Raw files sit untouched in raw_data. Clean files sit in clean_data.

## Cleaning summary

- Closed market days: the three markets do not share every trading day. Gold and the yield merged first, then the dollar index joined on date. Rows stay only when all three series have a close.
- Missing values: the outer merge produced 2,518 rows. Dropping rows without all three closes, plus the first row (no prior day for a return), left 2,503 rows with no nulls.
- Unit check: ^TNX closes range from 0.50 to 4.99 across the period, so the series reads in percent and not in tenths of a percent.
- Other problems: yfinance wrote a multi-row header into each raw file. The cleaning notebook flattens it and converts every price column to numeric.

The full cleaning log sits in notebooks/data_clean.ipynb and notebooks/data_add.ipynb.

## Definitions

- Daily return: percent change in close from the previous day, (close today minus close yesterday) divided by close yesterday, times 100. Applies to gold and the dollar index.
- Yield change: close today minus close yesterday, in percentage points. A yield is already a rate, so a point change reads more clearly than a percent change of a percent.
- Rolling correlation: 20 trading days, about one trading month.
- Volatile day: a day where the absolute gold daily return is at or above the median of all days (0.4883 percent). This gives 1,252 volatile days.
- Calm day: any other day. This gives 1,251 calm days.

The Tableau dashboard uses a 30-day rolling window and the mean absolute gold return (0.696 percent) as its volatile cutoff. Its rolling lines and volatile counts differ from the numbers below.

## Findings

1. Over the full period, gold returns correlate with dollar returns at -0.410 and with yield changes at -0.309. The dollar link is stronger.
2. The 20-day rolling correlation with the dollar ranges from -0.898 (2025-05-12) to 0.663 (2022-03-10). It changes sign.
3. The 20-day rolling correlation with yields ranges from -0.889 (2019-11-22) to 0.550 (2024-12-11). It also changes sign.
4. On volatile days, the correlation is -0.487 with the dollar and -0.377 with yields. On calm days, it is -0.193 and -0.146.
5. Split by halves, the first half (2016-01-05 to 2020-12-30) shows -0.402 with the dollar and -0.347 with yields. The second half (2020-12-31 to 2025-12-31) shows -0.417 and -0.289.
6. By calendar year, the dollar correlation stays negative every year. It runs from -0.594 in 2018 to -0.288 in 2020. The yield correlation also stays negative. It runs from -0.574 in 2019 to -0.077 in 2025.

Findings 1 to 4 come from notebooks/data_analyze.ipynb. Findings 5 and 6 come from [notebook name].

## Charts

![Rolling correlation](Images/rolling_correlation.png)
The 20-day rolling correlation of gold with the dollar and with yields swings between strongly negative and mildly positive.

![Gold against dollar returns](Images/gold_vs_dollar_scatter.png)
Gold and dollar daily returns slope downward together, with volatile days spread wider than calm days.

![Volatile against calm days](Images/volatile_vs_calm.png)
Both correlations are stronger on volatile days than on calm days.

## Dashboard

![Dashboard](Images/dashboard.png)

The dashboard is live on Tableau Public: [link]. It holds the rolling correlation, a returns scatter, the volatile against calm comparison, key numbers, and a year filter. The workbook sits in tableau.

## SQL

- sql/schema.sql creates the database and the market_data table.
- sql/queries.sql holds 9 queries. They cover daily returns against yearly averages (CTE and join), yearly averages, largest daily moves, threshold counts, a 20-day rolling average (window function), the most volatile month per year (RANK), volatile days per year (NTILE and CTE), volatile days after volatile days (LAG), and year over year change (LAG).

## Limits

- Correlation does not show cause.
- The results cover only 2016-01-05 to 2025-12-31. Other periods will differ.
- Markets close on different days, so rows follow the rule in the cleaning summary.
- Gold uses futures prices. Spot prices differ slightly.
- Daily data hides patterns inside the day.
- The project describes past data. It makes no forecast and gives no trading or financial advice.

## How to rerun

1. Install the libraries with pip install yfinance pandas numpy seaborn matplotlib sqlalchemy pymysql.
2. Set the file paths at the top of each notebook. They point to C:\gold vs usd.
3. Run the notebooks in this order: data_collect, data_clean, data_add, to_sql, data_analyze, tableau_prepare. Then run charts/chart.ipynb.
4. Run sql/schema.sql in MySQL. to_sql.ipynb loads the clean data into market_data. Then run sql/queries.sql.
5. Open the workbook in tableau with Tableau Public and point it at clean_data/tableau_cleaned.csv.

## Repo structure

- raw_data: untouched source files
- clean_data: cleaned and merged data, plus the Tableau file
- notebooks: collection, cleaning, return calculation, SQL load, analysis, Tableau prep
- charts: chart notebook
- sql: schema and queries
- Images: charts and dashboard screenshot
- tableau: Tableau workbook

## Tools

Python, Pandas, NumPy, Seaborn, Matplotlib, yfinance, MySQL, SQLAlchemy, Tableau Public, Git, GitHub

## Author

SK Fahad Uddin
GitHub: github.com/SkFahadUddin
LinkedIn: linkedin.com/in/sk-fahad-uddin-74a433394
