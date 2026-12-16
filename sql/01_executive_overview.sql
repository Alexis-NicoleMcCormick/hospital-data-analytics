-- Executive Overview View 
-- This view contains hospital-wide KPI calculations
CREATE OR REPLACE VIEW vw_hospital_executive_overview AS
with total_patients as
(select count(distinct(patient_id)) AS total_patients
from patients),

outpatient_encounters as
 (select COUNT(CASE WHEN encounter_type = 'Outpatient' THEN encounter_id END) AS outpatient_encounters,
 count(distinct(CASE when encounter_type = 'Outpatient' THEN patient_id END)) AS outpatient_patients
 FROM encounters),

hospital_admissions as
(select count(admission_id) AS total_admissions,
count(Distinct(patient_id)) AS admitted_patients
FROM admissions),

prev_discharge as
(select admission_id, patient_id, admission_date, discharge_date,
LAG(discharge_date) OVER(PARTITION BY patient_id ORDER BY admission_date, admission_id) AS prev_discharge
from admissions),

days_between as 
(select *, datediff(admission_date, prev_discharge) AS days_between,
datediff(CURRENT_DATE(), discharge_date) AS days_between_discharge
from prev_discharge),

readmissions as
(select *, (CASE WHEN days_between BETWEEN 0 AND 30 AND prev_discharge IS NOT NULL AND admission_date <= CURRENT_DATE() THEN 'readmission' END) AS readmission,
(CASE WHEN days_between_discharge >= 30 AND discharge_date IS NOT NULL THEN 'eligible discharge' END) AS eligible_discharge
FROM days_between),

total_readmissions as
(select COUNT(CASE WHEN readmission = 'readmission' THEN admission_id END) AS total_30_day_readmissions,
COUNT(CASE WHEN eligible_discharge = 'eligible discharge' THEN admission_id END) AS total_eligible_discharges
FROM readmissions),

readmission_rate as 
(select ROUND(((total_30_day_readmissions/NULLIF(total_eligible_discharges,0)) * 100),2) AS readmission_rate
FROM total_readmissions),

stays as
 (select count(stay_id) as total_stays
 FROM hospital_stays),
 
los as
(select datediff(discharge_date, admission_date) as los
from hospital_stays
where discharge_date IS NOT NULL),

avg_los as
(select ROUND((avg(los)),2) as avg_los FROM los),
 
safety_events as
(select COUNT(safety_event_id) AS total_safety_events,
COUNT( CASE WHEN preventable_flag = 'Yes' THEN  safety_event_id END) AS preventable_safety_events,
COUNT(DISTINCT(patient_id)) AS patients_with_incidents
FROM patient_safety_events),

operating_expenses as
 (select SUM(expense_amount) AS operating_expenses
 FROM department_expenses),
 
charges as
(select sum(quantity * unit_cost) AS total_patient_charges,
SUM(amount_paid) AS total_collections
FROM patient_charges),

collection_rate as
(select ROUND(((total_collections/NULLIF(total_patient_charges,0))*100),2) AS collection_rate
FROM charges)

select t.total_patients, e.outpatient_encounters, e.outpatient_patients, ha.total_admissions, ta.total_30_day_readmissions, 
ta.total_eligible_discharges, r.readmission_rate, ha.admitted_patients, s.total_stays, a.avg_los, se.total_safety_events, se.preventable_safety_events, se.patients_with_incidents,
 o.operating_expenses, c.total_patient_charges, c.total_collections, cr.collection_rate
FROM total_patients t
CROSS JOIN outpatient_encounters e
CROSS JOIN hospital_admissions ha
CROSS JOIN total_readmissions ta
CROSS JOIN readmission_rate r
CROSS JOIN stays s
CROSS JOIN avg_los a
CROSS JOIN safety_events se
CROSS JOIN operating_expenses o
CROSS JOIN charges c
CROSS JOIN collection_rate cr;

select * FROM vw_hospital_executive_overview;