/*
PROJECT: Hospital Data Analytics
QUERY: Monthly Hospital Activity 
PURPOSE:
This view is used to analyze monthly hospital admissions and outpatient encounters to identify trends in hospital activity

SQL SKILLS DEMONSTRATED:
- CREATE OR REPLACE VIEW
- Date Functions (DATE, DATE_SUB, DAYOFMONTH
- UNION ALL
- Aggregate Functions (COUNT)
- GROUP BY
- Data Transformation
*/


CREATE OR REPLACE VIEW vw_monthly_hospital_activity AS

SELECT
    DATE_SUB(
        DATE(encounter_date),
        INTERVAL DAYOFMONTH(encounter_date) - 1 DAY
    ) AS activity_month,
    'Outpatient Encounters' AS activity_type,
    COUNT(encounter_id) AS activity_count
FROM encounters
WHERE encounter_type = 'Outpatient'
  AND encounter_date IS NOT NULL
GROUP BY activity_month

UNION ALL

SELECT
    DATE_SUB(
        DATE(admission_date),
        INTERVAL DAYOFMONTH(admission_date) - 1 DAY
    ) AS activity_month,
    'Hospital Admissions' AS activity_type,
    COUNT(admission_id) AS activity_count
FROM admissions
WHERE admission_date IS NOT NULL
GROUP BY activity_month;

SELECT *
FROM vw_monthly_hospital_activity
ORDER BY activity_month, activity_type;