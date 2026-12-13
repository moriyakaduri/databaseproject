-- The queries at the end of Views.sql, with \timing for the measured run (audit/views_output.md).
\timing on
\echo 'Lab view, 10 results'
SELECT * FROM v_lab_results_overview ORDER BY resultid LIMIT 10;

\echo '1.1 Monthly laboratory dashboard'
SELECT * FROM v_lab_monthly_stats ORDER BY month DESC, category LIMIT 10;

\echo '1.2 Doctors with the most abnormal results and open alerts in the last observed quarter'
WITH period AS (
    SELECT date_trunc('quarter', max(resultedat)) AS quarter
    FROM v_lab_results_overview WHERE resultedat < DATE '2026-12-02'
), counts AS (
    SELECT doctorid, doctor_name, doctor_specialty, category, count(*) AS category_results
    FROM v_lab_results_overview CROSS JOIN period
    WHERE isabnormal AND open_alerts > 0 AND resultedat >= quarter
      AND resultedat < least(quarter + interval '3 months', DATE '2026-12-02')
    GROUP BY 1, 2, 3, 4
), ranked AS (
    SELECT *, sum(category_results) OVER (PARTITION BY doctorid) AS results,
           row_number() OVER (PARTITION BY doctorid ORDER BY category_results DESC, category) AS rank
    FROM counts
)
SELECT doctor_name, doctor_specialty, category AS leading_category, results
FROM ranked WHERE rank = 1 ORDER BY results DESC, doctorid LIMIT 5;

\echo 'Pharmacy view, 10 prescriptions'
SELECT * FROM v_pharmacy_prescriptions ORDER BY prescriptioncode LIMIT 10;

\echo '2.1 Monthly dispensing by ward and drug type'
SELECT * FROM v_ward_month_pharmacy_stats WHERE month >= DATE '2026-01-01' AND month < DATE '2027-01-01'
ORDER BY month DESC, wardtype, medication_type LIMIT 10;

\echo '2.2 Active prescriptions exposed to expiring batch or low stock'
SELECT prescriptioncode, patient_name, wardtype, medname, expirationdate, quantityinstock, minimumthreshold
FROM v_pharmacy_prescriptions WHERE prescription_status = 'Active'
  AND dateissued <= DATE '2026-12-01'
  AND (expirationdate BETWEEN DATE '2026-12-01' AND DATE '2026-12-01' + 90
       OR quantityinstock < minimumthreshold)
ORDER BY expirationdate, prescriptioncode LIMIT 10;

\echo 'Monitoring view, 10 obligations'
SELECT * FROM v_medication_monitoring_compliance ORDER BY prescriptioncode, testcode LIMIT 10;

\echo '3.1 Compliance for completed or overdue obligations'
SELECT wardtype, ingredientname, count(*) AS obligations,
       round(100.0 * count(*) FILTER (WHERE monitoring_status = 'Completed') / count(*), 2) AS compliance_pct
FROM v_medication_monitoring_compliance WHERE monitoring_status IN ('Completed','Overdue')
GROUP BY 1, 2 ORDER BY obligations DESC, wardtype, ingredientname LIMIT 10;

\echo '3.2 Simulated abnormal results in active prescriptions'
SELECT v.prescriptioncode, v.patient_name, v.ingredientname, v.testcode, v.resultedat, a.severity
FROM v_medication_monitoring_compliance v
JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'
WHERE v.prescription_status = 'Active' AND v.isabnormal
ORDER BY v.resultedat DESC, v.prescriptioncode, v.testcode, a.alertid LIMIT 10;
\timing off
