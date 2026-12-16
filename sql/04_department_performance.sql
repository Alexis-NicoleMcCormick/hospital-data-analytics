/*
PROJECT: Hospital Data Analytics
QUERY: Department Performance Analysis

PURPOSE:
Evaluate operational and financial performance across
hospital departments.

SQL SKILLS DEMONSTRATED:
- Common Table Expressions (CTEs)
- Multi-table JOIN operations
- LEFT JOIN to preserve department records
- Aggregate Functions (SUM, COUNT, AVG)
- Conditional Aggregation
- GROUP BY
- COALESCE for NULL Handling
- Financial KPI Calculations
- Data Aggregation Across Multiple Tables

BUSINESS APPLICATION:
Combines clinical, operational, and financial metrics
to compare department performance and identify areas
for further operational and financial review.
*/

CREATE OR REPLACE VIEW vw_department_performance AS
with dept_encounters as
(select department_id,
COUNT(CASE WHEN encounter_type = 'Outpatient' THEN encounter_id END) AS total_outpatient_encounters,
COUNT(DISTINCT(CASE WHEN encounter_type = 'Outpatient' THEN patient_id END)) AS total_outpatient_patients
FROM encounters
GROUP BY department_id),

dept_stays as
(select department_id, 
COUNT(stay_id) AS total_stays,
COUNT(distinct(patient_id)) AS total_patients
FROM hospital_stays
GROUP BY department_id),

los as
(select department_id,
datediff(discharge_date, admission_date) AS los
From hospital_stays
where discharge_date IS NOT NULL),

dept_avg_los as 
(select department_id,
ROUND((avg(los)),2) as avg_los
FROM los
GROUP BY department_id),

dept_safety as
(select department_id,
COUNT(safety_event_id) AS total_incidents,
COUNT(CASE WHEN preventable_flag = 'Yes' THEN safety_event_id END) AS preventable_incidents
FROM patient_safety_events
GROUP BY department_id),

dept_operating_expenses as
(select department_id,
SUM(expense_amount) AS operating_expenses
FROM department_expenses
GROUP BY department_id),

dept_charges_collections as
(select department_id,
SUM(quantity * unit_cost) AS charges,
SUM(amount_paid) AS collections
FROM patient_charges
GROUP BY department_id),

dept_collection_rate as
(select department_id,
ROUND(((collections/NULLIF(charges,0)) * 100),2) AS collection_rate
FROM dept_charges_collections)

select d.department_name, d.department_id, 
COALESCE(e.total_outpatient_encounters,0) AS total_outpatient_encounters,
COALESCE(e.total_outpatient_patients,0) AS total_outpatient_patients,
COALESCE(hs.total_stays,0) AS total_stays,
 COALESCE(hs.total_patients,0) AS total_patients,
 a.avg_los,
 COALESCE(s.total_incidents,0) AS total_incidents,
 COALESCE(s.preventable_incidents,0) AS preventable_incidents,
COALESCE(oe.operating_expenses,0) AS operating_expenses,
COALESCE(cc.charges,0) AS charges,
COALESCE(cc.collections,0) AS collections,
cr.collection_rate
FROM departments d
Left JOIN  dept_encounters e
ON d.department_id = e.department_id
LEFT JOIN dept_stays hs
ON d.department_id = hs.department_id
LEFT JOIN dept_avg_los a
ON d.department_id = a.department_id
LEFT JOIN dept_safety s
ON d.department_id = s.department_id
LEFT JOIN dept_operating_expenses oe
ON d.department_id = oe.department_id
LEFT JOIN dept_charges_collections cc
ON d.department_id = cc.department_id
LEFT JOIN dept_collection_rate cr
ON d.department_id = cr.department_id;

select * from vw_department_performance;