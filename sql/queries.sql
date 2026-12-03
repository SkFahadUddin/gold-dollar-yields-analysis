USE gold_vs_usd;
SELECT * FROM market_data;

ALTER TABLE market_data
MODIFY `Date` DATE NOT NULL;

ALTER TABLE market_data
ADD PRIMARY KEY (`Date`);

-- Query 1: Daily gold return against its year's average
-- Question: How far does each day's gold return sit from the average for its year?

WITH yearly_avg AS (
    SELECT
        YEAR(`Date`) AS `year`,
        AVG(gold_return_pct) AS avg_gold_return
    FROM market_data
    GROUP BY YEAR(`Date`)
)
SELECT 
m.`Date`,
YEAR(m.`Date`) as `year`,
m.gold_return_pct,
y.avg_gold_return,
m.gold_return_pct-y.avg_gold_return as difference_from_year_avg
FROM market_data as m
JOIN yearly_avg as y
	ON YEAR(`Date`) = y.`year`
ORDER BY m.`Date`;

-- Query 2: Yearly averages for each series
-- Question: How did gold, the dollar index, and the 10-year yield change from year to year?

SELECT
YEAR(`Date`) as `year`,
AVG(`Gold Close`) as avg_gold_close ,
AVG(`USD Close`) as avg_dollar_close,
AVG(`Treasury Close`) as avg_yield_close ,
AVG(`gold_return_pct`) as avg_gold_return,
AVG(`usd_return_pct`) as avg_dollar_return,
AVG(`treasure_return_pct`) as avg_yield_return 
from market_data
GROUP BY YEAR(`Date`);

-- Query 3: Largest daily moves for each series
-- Question: Which five days saw the biggest absolute move in gold, the dollar, and the yield?

(
SELECT `Date`, 'Gold' as asset ,gold_return_pct as return_pct
FROM market_data
ORDER BY ABS( gold_return_pct) DESC
LIMIT 5
)
UNION ALL
(
SELECT `Date`,'Dollar' as asset, usd_return_pct as return_pct
FROM market_data
ORDER BY ABS(usd_return_pct) DESC
LIMIT 5
)
UNION ALL
(
SELECT `Date`,'Treasury' as asset, treasure_return_pct as return_pct
FROM market_data
ORDER BY ABS( treasure_return_pct) DESC
LIMIT 5
);

-- Query 4: Gold and the dollar moving strongly in opposite directions
-- Question: How often did gold and the dollar both move beyond 0.5 percent in opposite directions?

(
SELECT YEAR(`Date`) , 'Gold' as asset , 'above 0.5' as 'threshold',COUNT(CASE WHEN gold_return_pct < 0.5  THEN 1 END) AS times_beyond_threshold
FROM market_data
GROUP BY YEAR(`Date`)
ORDER BY times_beyond_threshold DESC
LIMIT 5
)
UNION ALL
(
SELECT YEAR(`Date`) , 'Gold' as asset , 'below -0.5' as 'threshold',COUNT(CASE WHEN gold_return_pct < -0.5  THEN 1 END) AS times_beyond_threshold
FROM market_data
GROUP BY YEAR(`Date`)
ORDER BY times_beyond_threshold DESC
LIMIT 5
)
UNION ALL
(
SELECT YEAR(`Date`) , 'Dollar' as asset , 'above 0.5' as 'threshold',COUNT(CASE WHEN usd_return_pct < 0.5  THEN 1 END) AS times_beyond_threshold
FROM market_data
GROUP BY YEAR(`Date`)
ORDER BY times_beyond_threshold DESC
LIMIT 5
)
UNION ALL
(
SELECT YEAR(`Date`) , 'Dollar' as asset , 'below -0.5' as 'threshold',COUNT(CASE WHEN usd_return_pct < -0.5  THEN 1 END) AS times_beyond_threshold
FROM market_data
GROUP BY YEAR(`Date`)
ORDER BY times_beyond_threshold DESC
LIMIT 5
);

-- Query 6: 20 day rolling average of absolute gold return
-- Question: How does the typical size of gold's daily move change over time?

SELECT `Date` , 
AVG(ABS(gold_return_pct)) OVER(
ORDER BY `Date`
ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
) AS rolling_avg
FROM market_data
ORDER BY `Date` DESC;  

-- Query 7: Most volatile month in each year
-- Question: Which month had the largest average absolute gold return in each year?

WITH months_volatility AS (
 SELECT 
 YEAR(`Date`) AS years,
 MONTH(`Date`) AS months,
 AVG(ABS(gold_return_pct)) as avg_abs_gold
 FROM market_data
 GROUP BY  YEAR(`Date`),MONTH(`Date`)
 ),
 ranking_months AS  (
 SELECT
 years,
 months,
 avg_abs_gold,
 RANK() OVER (PARTITION BY years ORDER BY (avg_abs_gold) DESC ) AS month_rank
 FROM months_volatility
 )
 SELECT years,months,avg_abs_gold FROM ranking_months
 WHERE month_rank = 1
 ORDER BY years,months;

-- Query 8: Volatile days per year (CTE)
-- Question: How many volatile days fell in each year?

WITH daily_volatility AS (
  SELECT
    `Date`,
    CASE
      WHEN NTILE(5) OVER (ORDER BY ABS(gold_return_pct)) = 5
        THEN 'volatile'
      ELSE 'calm'
    END AS day_type
  FROM market_data
  WHERE gold_return_pct IS NOT NULL
),
yearly_volatile_days AS (
  SELECT
    YEAR(`Date`) AS year,
    COUNT(*) AS volatile_days
  FROM daily_volatility
  WHERE day_type = 'volatile'
  GROUP BY YEAR(`Date`)
)
SELECT year, volatile_days
FROM yearly_volatile_days
ORDER BY year;

-- Query 9: Volatile days that follow volatile days (LAG)
-- Question: How often does a volatile day follow another volatile day?

WITH buckets AS (
  SELECT
    `Date`,
    NTILE(5) OVER (ORDER BY ABS(gold_return_pct)) AS bucket
  FROM market_data
),
checked_days AS (
  SELECT
    `Date`,
    bucket,
    LAG(bucket) OVER (ORDER BY `Date`) AS previous_bucket
  FROM buckets
)
SELECT
  `Date`,
  YEAR(`Date`) AS year,
  COUNT(*) OVER (PARTITION BY YEAR(`Date`)) AS count_that_year
FROM checked_days
WHERE bucket = 5
  AND previous_bucket = 5
ORDER BY `Date`;

-- Query 10: Year over year change in yearly averages (LAG)
-- Question: How did each year's average gold close, dollar close, and yield change from the year before?

WITH yearly_avgs AS(
SELECT
YEAR(`Date`) as year,
AVG(`Gold Close`) as avg_gold_close ,
AVG(`USD Close`) as avg_dollar_close,
AVG(`Treasury Close`) as avg_yield_close ,
AVG(`gold_return_pct`) as avg_gold_return,
AVG(`usd_return_pct`) as avg_dollar_return,
AVG(`treasure_return_pct`) as avg_yield_return 
from market_data
GROUP BY YEAR(`Date`)
)
SELECT 
year,
avg_gold_close,
LAG(avg_gold_close) OVER (ORDER BY year) AS previous_avg_gold_close,
avg_dollar_close,
LAG(avg_dollar_close) OVER (ORDER BY year) AS previous_avg_dollar_close,
avg_yield_close ,
LAG(avg_yield_close) OVER (ORDER BY year) AS previous_avg_yield_close,
avg_gold_return,
LAG(avg_gold_return) OVER (ORDER BY year) AS previous_avg_gold_return,
avg_dollar_return,
LAG(avg_dollar_return) OVER (ORDER BY year) AS previous_avg_dollar_return,
avg_yield_return,
LAG(avg_yield_return ) OVER (ORDER BY year) AS previous_avg_yield_return
FROM yearly_avgs
ORDER BY year DESC;

