# Hospital Data Analytics: Clinical, Operational & Financial Performance

## Project Overview

This project uses MySQL and Tableau to analyze hospital data across clinical activity, departmental performance, financial operations, and patient safety.

The objective is to transform healthcare data into actionable insights that can help hospital leadership monitor performance, identify operational trends, and evaluate opportunities for improvement.

## Tools & Technologies

- **MySQL:** Data querying, transformation, aggregation, and analysis.
- **Tableau Desktop:** Data visualization and dashboard development.
- **SQL:** CTEs, joins, subqueries, window functions, conditional aggregation, date functions, and KPI calculations.

## Project Dashboards

### 1. Hospital Executive Overview

Provides a high-level view of hospital performance.

**Key Performance Indicators**
- Total patients
- Total admissions
- Outpatient encounters
- Average length of stay
- 30-day readmission rate
- Hospital collection rate

**Visualizations**
- Monthly hospital activity
- Monthly financial performance

![Hospital Executive Overview](dashboards/01_executive_overview.png)

### 2. Department Performance

Evaluates operational and financial performance across hospital departments.

**Metrics and Visualizations**
- Outpatient encounters by department
- Hospital stays by department
- Average length of stay
- Operating expenses
- Patient charges and collections
- Department collection rates

![Department Performance](dashboards/02_department_performance.png)

### 3. Clinical Quality & Patient Safety

Examines patient safety incidents, incident severity, and preventable events across departments.

**Key Performance Indicators**
- Total safety incidents
- Preventable incidents
- Incident-affected stay rate
- Major and critical incidents

**Visualizations**
- Safety incidents by department
- Major and critical incidents by department
- Incident-affected stay rate by department
- Preventable incidents by department

![Clinical Quality and Patient Safety](dashboards/03_clinical_quality_safety.png)

## SQL Analysis

SQL was used to create analytical views supporting the Tableau dashboards.

| SQL View | Analytical Purpose |
|---|---|
| `vw_hospital_executive_overview` | Hospital-wide performance metrics |
| `vw_monthly_hospital_activity` | Monthly admissions and outpatient activity |
| `vw_monthly_financial_performance` | Monthly charges, collections, and collection rates |
| `vw_department_performance` | Department-level operational and financial analysis |
| `vw_department_safety` | Department-level safety and incident analysis |

### SQL Skills Demonstrated

- Common Table Expressions (CTEs)
- Multi-table joins and LEFT JOINs
- Window functions, including LAG and DENSE_RANK
- Conditional aggregation using CASE WHEN
- Aggregate functions such as COUNT, SUM, and AVG
- Date functions and monthly trend analysis
- NULL handling with COALESCE and NULLIF
- KPI and percentage calculations
- Department-level performance ranking

## Key Findings

Analysis of the practice dataset identified several observations:

- Cardiology and Emergency recorded the highest total safety incident counts.
- Emergency had the highest number of preventable incidents.
- Cardiology had the highest incident-affected stay rate.
- Monthly clinical activity and financial metrics provide additional context for evaluating hospital performance.

## Business Applications

This project demonstrates how healthcare analytics can support:

- Hospital performance monitoring
- Departmental operational comparisons
- Financial collection analysis
- Patient safety monitoring
- Identification of potential areas for process improvement

## Repository Structure

```text
hospital-data-analytics/
├── README.md
├── sql/
│   ├── 01_executive_overview.sql
│   ├── 02_monthly_hospital_activity.sql
│   ├── 03_monthly_financial_performance.sql
│   ├── 04_department_performance.sql
│   └── 05_department_safety.sql
├── dashboards/
│   ├── 01_executive_overview.png
│   ├── 02_department_performance.png
│   └── 03_clinical_quality_safety.png
└── tableau/
    └── hospital_analytics.twbx
```

## Disclaimer

This project uses a practice dataset for educational and portfolio purposes. Findings are illustrative and should not be interpreted as validated conclusions about an actual healthcare organization.

## Skills Demonstrated

**MySQL | SQL | Healthcare Analytics | Data Analysis | Tableau | Data Visualization | Business Intelligence | KPI Development**
