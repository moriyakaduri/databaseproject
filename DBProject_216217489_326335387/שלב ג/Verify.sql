\echo 'Checking restored records, staged-schema cleanup and view coverage'
CREATE TEMP TABLE verification_assertion (check_name text PRIMARY KEY, ok boolean NOT NULL CHECK (ok));
INSERT INTO verification_assertion VALUES
 ('pharmacy schema removed', NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'pharmacy')),
 ('patients', (SELECT count(*) = 3500 FROM patient)),
 ('doctors', (SELECT count(*) = 1000 FROM doctor)),
 ('pharmacy patients', (SELECT count(*) = 500 FROM patient WHERE wardid IS NOT NULL)),
 ('pharmacy doctors', (SELECT count(*) = 500 FROM doctor WHERE nationalid IS NOT NULL)),
 ('prescriptions', (SELECT count(*) = 20000 FROM prescription WHERE patientid IS NOT NULL AND doctorid IS NOT NULL)),
 ('dispensing', (SELECT count(*) = 20000 FROM dispensing)),
 ('drawn_from', (SELECT count(*) = 500 FROM drawn_from)),
 ('fridgemed', (SELECT count(*) = 150 FROM fridgemed)),
 ('specialmed', (SELECT count(*) = 150 FROM specialmed)),
 ('regularmed', (SELECT count(*) = 200 FROM regularmed)),
 ('ward', (SELECT count(*) = 20 FROM ward)),
 ('medwarehouse', (SELECT count(*) = 500 FROM medwarehouse)),
 ('medication', (SELECT count(*) = 500 FROM medication WHERE ingredientid IS NOT NULL)),
 ('testtype', (SELECT count(*) = 500 FROM testtype)),
 ('labtechnician', (SELECT count(*) = 500 FROM labtechnician)),
 ('testorder', (SELECT count(*) BETWEEN 1000 AND 2500 FROM testorder WHERE prescriptioncode IS NOT NULL)
           AND (SELECT count(*) = 5000 FROM testorder WHERE prescriptioncode IS NULL)),
 ('labtest', (SELECT count(*) > 30000 FROM labtest)),
 ('testresult', (SELECT count(*) > 24000 FROM testresult)),
 ('labalert', (SELECT count(*) > 3157 FROM labalert)),
 ('ingredient catalog', (SELECT count(*) = 28 FROM activeingredient)),
 ('monitoring rules', (SELECT count(*) = 29 FROM monitoringrule)),
 ('public RxNorm identifiers', (SELECT count(*) = 28 FROM activeingredient WHERE rxcui IS NOT NULL)),
 ('public LOINC mappings', (SELECT count(*) = 20 FROM testtype WHERE loinccode IS NOT NULL)),
 ('foreign keys', (SELECT count(*) >= 21 AND bool_and(convalidated) FROM pg_constraint
                   WHERE contype = 'f' AND connamespace = 'public'::regnamespace)),
 ('laboratory view', (SELECT count(*) FROM v_lab_results_overview) = (SELECT count(*) FROM testresult)),
 ('pharmacy view', (SELECT count(*) = 20000 FROM v_pharmacy_prescriptions)),
 ('monitoring view', (SELECT count(DISTINCT monitoring_status) >= 3 FROM v_medication_monitoring_compliance)),
 ('license conflicts', (SELECT count(*) = 2 FROM integration_audit.conflict_log)),
 ('monitoring subject', NOT EXISTS (
      SELECT 1 FROM testorder o JOIN prescription p USING (prescriptioncode)
      WHERE o.patientid <> p.patientid OR o.doctorid <> p.doctorid)),
 ('scheduled tests lack results', NOT EXISTS (
      SELECT 1 FROM testorder o JOIN labtest l USING (orderid) JOIN testresult r USING (labtestid)
      WHERE o.prescriptioncode IS NOT NULL AND l.status = 'Scheduled'));
TABLE verification_assertion;
SELECT 'PASS' AS verification;
