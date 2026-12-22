# Sales Data Analysis Using MySQL (Advanced Beginner / Intermediate)

## Project overview
Analyse a fictional retail sales dataset using MySQL 8.0+. The project includes a raw CSV with a few deliberate data-quality issues, SQL checks, a cleaned analysis table, business KPIs and advanced analytical queries.

**Tools:** MySQL 8.0+, MySQL Workbench  
**Dataset:** 250+ synthetic rows. It is practice data, not real business/customer data.

## Files
- `sales_data_raw.csv` — raw practice dataset, including a few deliberate issues.
- `01_setup.sql` — creates the database and raw table.
- `02_cleaning_and_analysis.sql` — quality checks, cleaning, KPIs and analysis.

## Run instructions
1. Install MySQL Server 8.0+ and MySQL Workbench.
2. Open Workbench and connect to your local server.
3. Open `01_setup.sql` and execute it.
4. In Schemas, refresh `sales_analysis`.
5. Right-click `sales_analysis` > Table Data Import Wizard.
6. Select `sales_data_raw.csv`; import into the existing `sales_raw` table. Make sure the column mapping is correct.
7. Open `02_cleaning_and_analysis.sql`.
8. Run the script in order, preferably one section at a time. It first checks the raw data, then creates `sales_clean`, then runs analysis queries.
9. Refresh Tables to see both `sales_raw` and `sales_clean`.

## Skills demonstrated
- Data quality checks: duplicate IDs, blanks and invalid quantities.
- Data cleaning: TRIM, UPPER, NULL handling and filtering.
- SQL aggregation: SUM, COUNT, AVG, GROUP BY, HAVING.
- Business logic: CASE WHEN and KPI calculations.
- Advanced SQL: CTEs, subqueries, window functions, LAG, ROW_NUMBER.
- Analysis: monthly revenue change, product rankings, repeat customers, city revenue share and payment preferences.

## Important limitations
- The dataset is synthetic and intentionally small for learning.
- The cleaning step excludes rows with duplicate order IDs and rows with missing customer/city or invalid quantity. In a real project, you would investigate duplicates and missing values before deciding whether to remove or correct them.
- The monthly growth query compares months that have transactions in the dataset; it does not generate missing calendar months.

## Before adding to a resume
Run the project yourself, verify the output, understand the cleaning decisions and practise explaining at least five findings. Do not claim real business impact or real-world company data.
