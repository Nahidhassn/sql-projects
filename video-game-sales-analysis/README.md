# 🎮 Video Game Sales Analysis (MySQL)

An end-to-end SQL analysis of **16,598 video game sales records** (31 platforms, 12 genres, 579 publishers) to find what drives global video game sales.

## Dataset
Table `video_game_sales`: `Rank, Name, Platform, Year, Genre, Publisher, NA_Sales, EU_Sales, JP_Sales, Other_Sales, Global_Sales` (sales in millions of units).

Source: [Video Game Sales dataset on Kaggle](https://www.kaggle.com/gregorut/videogamesales) (originally scraped from vgchartz.com)

## Business Questions
1. Which games, publishers, genres and platforms sell the most?
2. How did sales change over the years?
3. Which regions drive sales, and do genre tastes differ by region?
4. How many titles are blockbusters vs. low sellers?

## SQL Skills Demonstrated
`SELECT` · `WHERE` · `GROUP BY` · `HAVING` · `CASE WHEN` · Aggregate functions · Subqueries · CTEs · `RANK()` · `ROW_NUMBER()` · `LAG()` · `SUM() OVER()`

## Key Insights

**Overall**
- Total global sales: **8,920.44M** units; average per title: **0.54M**.
- Data quality: **271** rows have no release year and **261** have no known publisher (`N/A` / `Unknown`).

**Games**
- **Wii Sports** is the best-selling title with **82.74M** units, followed by **Grand Theft Auto V** (55.92M across platforms) and **Super Mario Bros.** (45.31M across platforms).
- Only **62 titles (0.37%)** sold 10M+ copies, while **87.46%** sold under 1M. Sales are heavily concentrated in a few hits.

**Publishers**
- **Nintendo** leads with **1,786.56M** units (about 20% of all sales), ahead of **Electronic Arts** (1,110.32M) and **Activision** (727.46M).
- Nintendo averages about **2.5M units per title** (703 titles) versus about **0.8M** for EA (1,351 titles): fewer games, much higher impact per game.

**Genres and platforms**
- **Action** is the top genre (19.63%), then **Sports** (14.92%) and **Shooter** (11.63%). These three make up about 46% of all sales.
- **PS2** is the top platform (1,255.64M), followed by **X360** (979.96M) and **PS3** (957.84M).

**Regions**
- North America contributes about **49%** of sales, Europe about **27%**, Japan about **14%** and other regions about **9%**.
- Japan behaves differently: **Role-Playing** is its top genre (352.31M), while Action leads in North America and Europe and Shooter sells very little in Japan (38.28M).

**Trend**
- Sales grew strongly from the mid-1990s and peaked in **2008 (678.90M)**, then declined every year except 2013.
- Records for 2016 are only partially complete and later years (2017, 2020) contain almost no data, so the sharp drops at the end of the series reflect missing data, not a real collapse. The year-over-year query therefore stops at 2016.

## Conclusion
- The market is **hit-driven**: a small number of titles and publishers produce a very large share of sales.
- **Action, Sports and Shooter** games on major consoles (PS2, X360, PS3) are the strongest performers worldwide.
- **Regional strategy matters**: Western markets favour Action and Shooter, while Japan favours Role-Playing games.
- Quality beats quantity: Nintendo earns far more per title than publishers with much larger catalogues.
- Limitation: data from 2016 onward is incomplete, so recent-trend conclusions should be treated carefully.

## Screenshots

![Top Publishers](screenshots/01_top_publishers.png)
![Genre Market Share](screenshots/02_genre_share.png)
![Year-over-Year Growth](screenshots/03_yoy_growth.png)

## Repository
- `video_game_sales_analysis.sql`: all queries, from data checks to window functions
- `screenshots/`: query outputs

## How to Run
1. Import the CSV into MySQL as `video_game_sales` inside `video_game_sales_db` (set the `Year` column type to TEXT during import, because some rows contain `N/A`).
2. Run `video_game_sales_analysis.sql` section by section. The data cleaning step converts `Year` to INT.

## Author
Nahid · [LinkedIn](https://www.linkedin.com/in/md-nahid-hassan-3a9257419/) · [nahidhassan.ctc@gmail.com](mailto:nahidhassan.ctc@gmail.com)
