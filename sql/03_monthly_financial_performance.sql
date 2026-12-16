/*
PROJECT: Hospital Data Analytics
QUERY: Monthly Financial Performance

PURPOSE:
Evaluate monthly patient charges, collections, and
collection rates to monitor hospital financial performance.

SQL SKILLS DEMONSTRATED:
- CREATE OR REPLACE VIEW
- Aggregate Functions (SUM)
- COALESCE for NULL handling
- NULLIF for division-by-zero protection
- ROUND for numerical formatting
- Date Functions (DATE, DATE_SUB, DAYOFMONTH)
- GROUP BY
- Financial KPI Calculations

BUSINESS APPLICATION:
Provides monthly financial metrics to help evaluate
revenue collection trends and compare patient charges
against collections.
*/

CREATE OR REPLACE VIEW vw_monthly_financial_performance AS
SELECT
    DATE_SUB(
        DATE(charge_date),
        INTERVAL DAYOFMONTH(charge_date) - 1 DAY
    ) AS financial_month,
    SUM(quantity * unit_cost) AS total_patient_charges,
    SUM(COALESCE(amount_paid, 0)) AS total_collections,
    ROUND(
        SUM(COALESCE(amount_paid, 0)) /
        NULLIF(SUM(quantity * unit_cost), 0) * 100,
        2
    ) AS collection_rate
FROM patient_charges
WHERE charge_date IS NOT NULL
GROUP BY financial_month;
