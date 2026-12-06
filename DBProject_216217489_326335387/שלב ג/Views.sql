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

-- Demonstrations and the six documented business queries.
\if :{?skip_examples}
\else
\ir ViewQueries.sql
\endif
