/*
PROJECT: Hospital Data Analytics
QUERY: Department Safety Analysis

PURPOSE:
Evaluate patient safety incidents, incident severity,
preventable events, and incident-affected hospital stays
across departments.

SQL SKILLS DEMONSTRATED:
- Common Table Expressions (CTEs)
- Multi-table JOIN operations
- LEFT JOIN
- Window Functions (DENSE_RANK)
- Conditional Aggregation (CASE WHEN)
- COUNT(DISTINCT)
- Date Range Comparisons
- Aggregate Functions (COUNT, SUM)
- Percentage Calculations
- Department-Level Ranking

BUSINESS APPLICATION:
Identifies departments with higher incident volumes,
greater proportions of major and critical events, and
potential opportunities for patient safety improvement.
*/

CREATE OR REPLACE VIEW vw_department_safety AS
 with dept_hospital_stays as
(select department_id, 
COUNT(stay_id) AS total_stays
FROM hospital_stays
GROUP BY department_id),

hospital_safety_analysis as
(select h.department_id, h.patient_id, h.stay_id, h.admission_date, h.discharge_date, s.safety_event_id, s.event_date
FROM hospital_stays h
JOIN patient_safety_events s
On h.patient_id = s.patient_id
WHERE s.event_date BETWEEN h.admission_date AND h.discharge_date),

hospital_safety_stay as
(select department_id,
COUNT(distinct(stay_id)) AS hospital_safety_stay
FROM hospital_safety_analysis
GROUP BY department_id),

incident_stay_percent as
(select d.department_id, ROUND(((COALESCE(hss.hospital_safety_stay,0)/ NULLIF(d.total_stays,0)) *100),2) AS incident_stay_percent
FROM dept_hospital_stays d LEFT JOIN hospital_safety_stay hss
ON d.department_id = hss.department_id),

incident_stay_rank as
(select d.department_id, 
CASE WHEN d.total_stays IS NOT NULL THEN DENSE_RANK()OVER(ORDER BY isp.incident_stay_percent desc) END AS dept_incident_stay_percent_rank
FROM incident_stay_percent isp
LEFT JOIN dept_hospital_stays d
ON isp.department_id = d.department_id),

dept_safety as
(select department_id,
COUNT(safety_event_id) AS total_incidents,
COUNT(CASE WHEN severity = 'Minor' THEN safety_event_id END) AS minor_incidents,
COUNT(CASE WHEN severity = 'Moderate' THEN safety_event_id END) AS moderate_incidents,
COUNT(CASE WHEN severity = 'Major' THEN safety_event_id END) AS major_incidents,
COUNT(CASE WHEN severity = 'Critical' THEN safety_event_id END) AS critical_incidents,
COUNT(CASE WHEN preventable_flag = 'Yes' THEN safety_event_id END) AS preventable_incidents,
COUNT(DISTINCT(patient_id)) AS patients_with_incidents
FROM patient_safety_events
GROUP BY department_id),

dept_incident_percent as
(select department_id,
ROUND((((major_incidents + critical_incidents)/ NULLIF(total_incidents,0)) * 100),2) AS percent_major_critical_events,
ROUND(((preventable_incidents/NULLIF(total_incidents,0)) * 100),2) AS preventable_incident_percent
FROM dept_safety)

select d.department_name, d.department_id,
COALESCE(dh.total_stays,0) AS total_stays,
COALESCE(hss.hospital_safety_stay,0) AS hospital_safety_stay,
COALESCE(isp.incident_stay_percent,0) AS incident_stay_percent, 
COALESCE(ds.total_incidents,0) AS total_incidents,
COALESCE(ds.minor_incidents,0) AS minor_incidents,
COALESCE(ds.moderate_incidents,0) AS moderate_incidents,
COALESCE(ds.major_incidents,0) AS major_incidents,
COALESCE(ds.critical_incidents,0) AS critical_incidents,
(COALESCE(ds.major_incidents,0) + COALESCE(ds.critical_incidents,0)) AS major_critical_events,
COALESCE(ds.preventable_incidents,0) AS preventable_incidents,
COALESCE(ds.patients_with_incidents,0) AS patients_with_incidents,
dip.percent_major_critical_events,
dip.preventable_incident_percent,
isr.dept_incident_stay_percent_rank
FROM departments d
LEFT JOIN dept_hospital_stays dh
ON d.department_id = dh.department_id
LEFT JOIN hospital_safety_stay hss
ON d.department_id = hss.department_id
LEFT JOIN incident_stay_percent isp
ON d.department_id = isp.department_id
LEFT JOIN dept_safety ds
ON d.department_id = ds.department_id
LEFT JOIN dept_incident_percent dip
ON d.department_id = dip.department_id
LEFT JOIN incident_stay_rank isr
ON d.department_id = isr.department_id;

select * from vw_department_safety;