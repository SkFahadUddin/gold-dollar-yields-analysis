# Gold, the US Dollar, and Treasury Yields

An analysis of how daily gold returns move with the US Dollar Index and the 10-year Treasury yield, built with SQL, Python, and Tableau Public.

Live dashboard: [Tableau Public link]

## Question

How strongly does gold move with the US dollar and with 10-year Treasury yields, does the link stay stable over time, and does it change on volatile days?

Sub-questions:
1. How strong is the correlation between daily gold returns and each of the other two series?
2. Does the rolling correlation stay stable, or does it change across years?
3. Does the link look different on volatile days than on calm days?

## Why it matters

Analysts often watch the US dollar and Treasury yields when they discuss gold prices. This project measures how strong that link is in the data and whether it holds over time. It makes no claim about cause.

## Data

| Series | Source | Unit | Date range |
|---|---|---|---|
| Gold (daily) | [source] | [unit] | [start to end] |
| US Dollar Index | [source] | index points | [start to end] |
| 10-year Treasury yield | [source] | [percent or yield points] | [start to end] |

- Merged rows: [number]
- Raw files sit untouched in data/raw. Clean files sit in data/clean.

## Cleaning summary

- Closed market days: [your rule, for example: rows are kept only when all three markets traded, or the last value is carried forward]
- Missing values: [what you found and what you did]
- Unit check: [how you confirmed the yield scale]
- Other problems: [one line each]

The full cleaning log sits in notebooks/[notebook name].

## Definitions

- Daily return: [formula, for example: percent change in close from the previous day]
- Yield change: [formula, and why you chose it]
- Rolling correlation: [window length] trading days, chosen because [reason]
- Volatile day: a day where gold's range falls in the top 20 percent of all days, using the same rule as my gold volatility project
- Calm day: any other day

## Findings

1. [Finding with a number, for example: Over the full period, the correlation between gold returns and dollar returns is X.]
2. [Finding on the yield correlation, with a number.]
3. [Finding on stability: strongest and weakest periods, with numbers.]
4. [Finding on volatile days against calm days, with numbers.]
5. [Finding from the split by halves, with numbers.]

Every number above comes from a saved table in the notebooks and the SQL queries.

## Charts

![Rolling correlation](images/rolling_correlation.png)
[One sentence on what the chart shows.]

![Gold against dollar returns](images/gold_vs_dollar_scatter.png)
[One sentence on what the chart shows.]

![Volatile against calm days](images/volatile_vs_calm.png)
[One sentence on what the chart shows.]

## Dashboard

![Dashboard](images/dashboard.png)

The dashboard is live on Tableau Public: [link]. It holds the rolling correlation, a returns scatter, the volatile against calm comparison, key numbers, and a year filter.

## SQL

- sql/schema.sql creates the database and tables.
- sql/queries.sql holds [number] queries covering joins across the three series, yearly averages, largest daily moves, volatile against calm days, rolling averages with window functions, a CTE, and LAG.
- Two results were cross checked against Pandas and matched.

## Limits

- Correlation does not show cause.
- The results cover only [date range] and may differ in other periods.
- Markets close on different days, so rows follow the rule in the cleaning summary.
- Daily data hides patterns inside the day.
- The project describes past data. It makes no forecast and gives no trading or financial advice.

## How to rerun

1. Install the libraries with pip install -r requirements.txt.
2. Place the raw files in data/raw, or rerun the download notebook.
3. Run the notebooks in numeric order.
4. Run sql/schema.sql in MySQL, then load the clean data and run sql/queries.sql.
5. Open the exported file in dashboard/ with Tableau Public to rebuild the dashboard.

## Repo structure

- data/raw: untouched source files
- data/clean: cleaned and merged data
- notebooks: collection, cleaning, and analysis
- sql: schema and queries
- images: charts and screenshots
- dashboard: exported data file and a screenshot
- requirements.txt

## Tools

Python, Pandas, NumPy, Seaborn, Matplotlib, MySQL, SQLAlchemy, Tableau Public, Git, GitHub

## Author

SK Fahad Uddin
GitHub: github.com/SkFahadUddin
LinkedIn: linkedin.com/in/sk-fahad-uddin-74a433394