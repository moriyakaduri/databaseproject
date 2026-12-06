-- Deterministic educational fixture. Monitoring windows and thresholds are simulated.
BEGIN;
SET LOCAL search_path = public, pg_catalog;
CREATE TEMP TABLE ingredient_spelling ON COMMIT DROP AS
SELECT DISTINCT regexp_replace(lower(btrim(medname)), '\s+[0-9]+$', '') AS source_name,
       CASE regexp_replace(lower(btrim(medname)), '\s+[0-9]+$', '')
            WHEN 'humira' THEN 'adalimumab'
            WHEN 'ozempic' THEN 'semaglutide'
            WHEN 'optalgin' THEN 'metamizole'
            WHEN 'ritalin' THEN 'methylphenidate'
            WHEN 'paracetamol' THEN 'acetaminophen'
            WHEN 'hepatitis' THEN 'hepatitis (unspecified)'
            ELSE regexp_replace(lower(btrim(medname)), '\s+[0-9]+$', '')
       END AS ingredientname
FROM medication;

INSERT INTO activeingredient (ingredientname, datasource, retrievedon)
SELECT DISTINCT ingredientname, 'Pharmacy Stage B fixture', DATE '2026-12-01'
FROM ingredient_spelling ORDER BY ingredientname;

UPDATE medication m SET ingredientid = a.ingredientid
FROM ingredient_spelling s JOIN activeingredient a USING (ingredientname)
WHERE s.source_name = regexp_replace(lower(btrim(m.medname)), '\s+[0-9]+$', '');
ALTER TABLE medication ALTER COLUMN ingredientid SET NOT NULL;

CREATE TEMP TABLE rule_fixture (
    ingredient text,
    testcode text,
    days integer,
    PRIMARY KEY (ingredient, testcode)
) ON COMMIT DROP;
INSERT INTO rule_fixture VALUES
    ('metformin','CREA',30), ('metformin','HBA1C',90),
    ('insulin glargine','GLU',14), ('insulin glargine','HBA1C',90), ('insulin glargine','K',14),
    ('semaglutide','HBA1C',90), ('semaglutide','GLU',30),
    ('simvastatin','ALT',30), ('simvastatin','AST',30), ('simvastatin','LDL',90), ('simvastatin','CHOL',90),
    ('ibuprofen','CREA',30), ('ibuprofen','HGB',30),
    ('aspirin','HGB',30), ('aspirin','PLT',30),
    ('acetaminophen','ALT',30), ('acetaminophen','AST',30),
    ('adalimumab','WBC',60), ('adalimumab','ALT',60), ('adalimumab','CRP',60),
    ('infliximab','WBC',60), ('infliximab','ALT',60), ('infliximab','CRP',60),
    ('amoxicillin','WBC',14), ('amoxicillin','CRP',14),
    ('metamizole','WBC',14), ('calcitonin','CA',30),
    ('epinephrine','GLU',7), ('epinephrine','K',7);

INSERT INTO monitoringrule
SELECT a.ingredientid, t.testtypeid, f.days, 'Internal educational fixture', NULL
FROM rule_fixture f JOIN activeingredient a ON a.ingredientname = f.ingredient
JOIN testtype t ON t.testcode = f.testcode;

CREATE TEMP TABLE quantities (testcode text PRIMARY KEY, typical numeric, simulated_high numeric) ON COMMIT DROP;
INSERT INTO quantities VALUES
    ('CREA',0.95,1.8), ('HBA1C',5.3,8.2), ('GLU',95,168), ('K',4.1,5.8),
    ('ALT',26,88), ('AST',23,74), ('LDL',95,168), ('CHOL',165,253),
    ('HGB',13.8,18.3), ('PLT',254,530), ('WBC',7.1,16.1), ('CRP',2.5,22), ('CA',9.4,11.3);

INSERT INTO testorder (orderedat, priority, notes, patientid, doctorid, prescriptioncode)
SELECT p.dateissued + 1 + mod(p.prescriptioncode, r.window) + TIME '08:00',
       CASE p.urgencystatus WHEN 'Emergency' THEN 'STAT' WHEN 'Urgent' THEN 'Urgent' ELSE 'Routine' END,
       'Stage C simulated monitoring', p.patientid, p.doctorid, p.prescriptioncode
FROM prescription p JOIN medication m USING (medicationcode)
CROSS JOIN LATERAL (
    SELECT min(maxdaysafterprescription) AS window FROM monitoringrule WHERE ingredientid = m.ingredientid
) r
WHERE p.status IN ('Active', 'Completed') AND mod(p.prescriptioncode, 100) < 40 AND r.window IS NOT NULL
ORDER BY p.prescriptioncode;

INSERT INTO labtest (status, performedlocation, scheduledat, startedat, completedat, orderid, testtypeid)
SELECT CASE WHEN o.orderedat::date <= DATE '2026-12-01' THEN 'Completed' ELSE 'Scheduled' END,
       'Simulated monitoring', o.orderedat,
       CASE WHEN o.orderedat::date <= DATE '2026-12-01' THEN o.orderedat + interval '1 hour' END,
       CASE WHEN o.orderedat::date <= DATE '2026-12-01' THEN o.orderedat + interval '2 hours' END,
       o.orderid, r.testtypeid
FROM testorder o JOIN prescription p USING (prescriptioncode)
JOIN medication m USING (medicationcode) JOIN monitoringrule r USING (ingredientid)
ORDER BY o.orderid, r.testtypeid;

INSERT INTO testresult (numericvalue, unit, resultedat, isabnormal, labtestid)
SELECT CASE WHEN mod(l.labtestid, 5) = 0 THEN q.simulated_high ELSE q.typical END,
       t.defaultunit, l.completedat + interval '30 minutes', mod(l.labtestid, 5) = 0, l.labtestid
FROM labtest l JOIN testorder o USING (orderid) JOIN testtype t USING (testtypeid)
JOIN quantities q USING (testcode)
WHERE o.prescriptioncode IS NOT NULL AND l.status = 'Completed'
ORDER BY l.labtestid;

INSERT INTO labalert (severity, message, createdat, status, resultid)
SELECT CASE WHEN mod(r.labtestid, 10) = 0 THEN 'High' ELSE 'Medium' END,
       'Stage C simulated abnormal result', r.resultedat, 'Open', r.resultid
FROM testresult r JOIN labtest l USING (labtestid) JOIN testorder o USING (orderid)
WHERE o.prescriptioncode IS NOT NULL AND r.isabnormal
ORDER BY r.resultid;

INSERT INTO integration_audit.run_log VALUES ('03_fixture', 'Deterministic educational monitoring populated');
COMMIT;
