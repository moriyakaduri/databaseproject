CREATE OR REPLACE VIEW v_lab_results_overview AS
SELECT r.resultid, l.labtestid, o.orderid,
       p.patientid, p.idnumber AS patient_idnumber, concat_ws(' ', p.firstname, p.lastname) AS patient_name,
       d.doctorid, concat_ws(' ', d.firstname, d.lastname) AS doctor_name, d.specialty AS doctor_specialty,
       tt.testcode, tt.testname, tt.category, o.priority, o.orderedat, l.completedat, r.resultedat,
       r.numericvalue, r.textvalue, coalesce(r.unit, tt.defaultunit) AS unit, r.isabnormal,
       round(extract(epoch FROM (r.resultedat - o.orderedat)) / 3600, 1) AS turnaround_hours,
       coalesce(a.open_alerts, 0) AS open_alerts
FROM testresult r JOIN labtest l USING (labtestid)
JOIN testorder o USING (orderid) JOIN patient p USING (patientid) JOIN doctor d USING (doctorid)
JOIN testtype tt USING (testtypeid)
LEFT JOIN (SELECT resultid, count(*) AS open_alerts FROM labalert WHERE status = 'Open' GROUP BY resultid) a
    USING (resultid);
COMMENT ON VIEW v_lab_results_overview IS 'תוצאות מעבדה, זמן תגובה והתראות פתוחות';

-- Laboratory dashboard, monthly breakdown.
CREATE OR REPLACE VIEW v_lab_monthly_stats AS
SELECT date_trunc('month', resultedat)::date AS month, category, count(*) AS results,
       round(avg(turnaround_hours), 2) AS avg_hours,
       round(100.0 * count(*) FILTER (WHERE isabnormal) / count(*), 2) AS abnormal_pct
FROM v_lab_results_overview GROUP BY 1, 2;

CREATE OR REPLACE VIEW v_pharmacy_prescriptions AS
SELECT pr.prescriptioncode, pr.dateissued, pr.status AS prescription_status, pr.urgencystatus,
       pr.quantityrequested, pr.doseinstructions,
       p.patientid, p.idnumber AS patient_idnumber, concat_ws(' ',p.firstname,p.lastname) AS patient_name,
       w.wardid, w.wardtype, w.floor, d.doctorid, concat_ws(' ',d.firstname,d.lastname) AS doctor_name,
       d.specialty, m.medicationcode, m.medname, m.dosage, m.form,
       CASE WHEN s.medicationcode IS NOT NULL THEN 'Special'
            WHEN f.medicationcode IS NOT NULL THEN 'Fridge'
            WHEN g.medicationcode IS NOT NULL THEN 'Regular' ELSE 'Unclassified' END AS medication_type,
       mw.quantityinstock, mw.minimumthreshold, mw.expirationdate,
       ds.dispenseid, ds.dispensedate, ds.dispensestatus, ds.quantitydispensed,
       ds.dispensedate - pr.dateissued AS days_to_dispense,
       ds.dispensedate < pr.dateissued AS date_anomaly
FROM prescription pr JOIN patient p USING (patientid) LEFT JOIN ward w USING (wardid)
JOIN doctor d USING (doctorid) JOIN medication m USING (medicationcode)
JOIN medwarehouse mw USING (inventoryid) LEFT JOIN dispensing ds USING (dispenseid)
LEFT JOIN specialmed s ON s.medicationcode = m.medicationcode
LEFT JOIN fridgemed f ON f.medicationcode = m.medicationcode
LEFT JOIN regularmed g ON g.medicationcode = m.medicationcode;
COMMENT ON VIEW v_pharmacy_prescriptions IS 'מרשמים, מלאי, ניפוק וסימון תאריכים חריגים';

-- Pharmacy dashboard, monthly breakdown.
CREATE OR REPLACE VIEW v_ward_month_pharmacy_stats AS
SELECT date_trunc('month', dateissued)::date AS month, wardtype, medication_type, count(*) AS prescriptions,
       round(100.0 * count(*) FILTER (WHERE dispensestatus = 'Completed') / count(*), 2) AS completed_pct,
       round(avg(days_to_dispense) FILTER (WHERE NOT date_anomaly), 2) AS avg_days
FROM v_pharmacy_prescriptions GROUP BY 1, 2, 3;

-- One row per required test per eligible prescription. Due dates are compared with the
-- fixture reference date. The first in-window result determines compliance.
CREATE OR REPLACE VIEW v_medication_monitoring_compliance AS
SELECT pr.prescriptioncode, pr.patientid, concat_ws(' ',p.firstname,p.lastname) AS patient_name,
       w.wardtype, a.ingredientname, pr.status AS prescription_status, pr.dateissued,
       t.testcode, pr.dateissued + rule.maxdaysafterprescription AS due_date,
       res.resultid, res.resultedat, res.resultedat::date - pr.dateissued AS days_to_result, res.isabnormal,
       CASE WHEN pr.dateissued > DATE '2026-12-01' THEN 'Future'
            WHEN res.resultid IS NOT NULL THEN 'Completed'
            WHEN pr.dateissued + rule.maxdaysafterprescription < DATE '2026-12-01' THEN 'Overdue'
            ELSE 'Pending' END AS monitoring_status
FROM prescription pr JOIN patient p USING (patientid) LEFT JOIN ward w USING (wardid)
JOIN medication m USING (medicationcode) JOIN activeingredient a USING (ingredientid)
JOIN monitoringrule rule ON rule.ingredientid = a.ingredientid
JOIN testtype t USING (testtypeid)
LEFT JOIN LATERAL (
    SELECT r.resultid, r.resultedat, r.isabnormal
    FROM testorder o JOIN labtest l USING (orderid) JOIN testresult r USING (labtestid)
    WHERE o.prescriptioncode = pr.prescriptioncode AND o.patientid = pr.patientid
      AND l.testtypeid = rule.testtypeid AND r.resultedat >= pr.dateissued
      AND r.resultedat < pr.dateissued + rule.maxdaysafterprescription + 1
      AND r.resultedat < DATE '2026-12-02'
    ORDER BY r.resultedat, r.resultid LIMIT 1
) res ON true
WHERE pr.status IN ('Active', 'Completed');
COMMENT ON VIEW v_medication_monitoring_compliance IS 'הדגמת לימוד של ניטור תרופתי חוצה אגפים';

-- =====================================================================
-- Queries on the views: 10 rows from each view and the two business
-- queries per view (1.1-3.2). Plain SQL, so the file also runs in pgAdmin.
-- ViewQueries.sql holds the same queries with \timing for the measured run.
-- =====================================================================

-- Lab view, 10 results
SELECT * FROM v_lab_results_overview ORDER BY resultid LIMIT 10;

-- 1.1 Monthly laboratory dashboard
SELECT * FROM v_lab_monthly_stats ORDER BY month DESC, category LIMIT 10;

-- 1.2 Doctors with the most abnormal results and open alerts in the last observed quarter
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

-- Pharmacy view, 10 prescriptions
SELECT * FROM v_pharmacy_prescriptions ORDER BY prescriptioncode LIMIT 10;

-- 2.1 Monthly dispensing by ward and drug type
SELECT * FROM v_ward_month_pharmacy_stats WHERE month >= DATE '2026-01-01' AND month < DATE '2027-01-01'
ORDER BY month DESC, wardtype, medication_type LIMIT 10;

-- 2.2 Active prescriptions exposed to expiring batch or low stock
SELECT prescriptioncode, patient_name, wardtype, medname, expirationdate, quantityinstock, minimumthreshold
FROM v_pharmacy_prescriptions WHERE prescription_status = 'Active'
  AND dateissued <= DATE '2026-12-01'
  AND (expirationdate BETWEEN DATE '2026-12-01' AND DATE '2026-12-01' + 90
       OR quantityinstock < minimumthreshold)
ORDER BY expirationdate, prescriptioncode LIMIT 10;

-- Monitoring view, 10 obligations
SELECT * FROM v_medication_monitoring_compliance ORDER BY prescriptioncode, testcode LIMIT 10;

-- 3.1 Compliance for completed or overdue obligations
SELECT wardtype, ingredientname, count(*) AS obligations,
       round(100.0 * count(*) FILTER (WHERE monitoring_status = 'Completed') / count(*), 2) AS compliance_pct
FROM v_medication_monitoring_compliance WHERE monitoring_status IN ('Completed','Overdue')
GROUP BY 1, 2 ORDER BY obligations DESC, wardtype, ingredientname LIMIT 10;

-- 3.2 Simulated abnormal results in active prescriptions
SELECT v.prescriptioncode, v.patient_name, v.ingredientname, v.testcode, v.resultedat, a.severity
FROM v_medication_monitoring_compliance v
JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'
WHERE v.prescription_status = 'Active' AND v.isabnormal
ORDER BY v.resultedat DESC, v.prescriptioncode, v.testcode, a.alertid LIMIT 10;
