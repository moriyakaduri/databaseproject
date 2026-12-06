-- Run before integration while both source schemas are intact.
\echo 'Source counts'
SELECT format('SELECT %L AS table_name, count(*) AS rows FROM %I.%I',
              table_schema || '.' || table_name, table_schema, table_name)
FROM information_schema.tables WHERE table_schema IN ('public', 'pharmacy') AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name
\gexec
SELECT count(*) AS patient_national_id_overlap
FROM public.patient p JOIN pharmacy.patient s ON p.idnumber = btrim(s.id);
SELECT count(*) AS patient_demographic_overlap
FROM public.patient p JOIN pharmacy.patient s
ON (p.firstname,p.lastname,p.dateofbirth) = (s.firstname,s.lastname,s.dateofbirth);
SELECT count(*) AS doctor_license_overlap
FROM public.doctor d JOIN pharmacy.doctor s ON d.licensenumber = s.licensenum;
SELECT count(*) AS doctor_name_overlap
FROM public.doctor d JOIN pharmacy.doctor s ON (d.firstname,d.lastname) = (s.firstname,s.lastname);
SELECT licensenum, count(*) FROM pharmacy.doctor GROUP BY licensenum HAVING count(*) > 1 ORDER BY licensenum;
SELECT sum(rows - 1) AS surplus_emails, count(*) AS repeated_email_values
FROM (SELECT count(*) AS rows FROM pharmacy.doctor GROUP BY email HAVING count(*) > 1) g;
SELECT count(*) AS head_number_matches FROM pharmacy.ward w JOIN pharmacy.doctor d ON w.headnumid = d.doctorid;
SELECT wardid, wardtype, floor FROM pharmacy.ward WHERE wardtype = 'Laboratories';
SELECT count(*) AS linked_dispensings, count(*) FILTER (WHERE d.dispensedate < p.dateissued) AS date_anomalies
FROM pharmacy.prescription p JOIN pharmacy.dispensing d USING (dispenseid);
SELECT count(*) AS prescriptions_after_reference_date
FROM pharmacy.prescription WHERE dateissued > DATE '2026-12-01';
SELECT count(DISTINCT inventoryid) AS warehouse_rows_referenced FROM pharmacy.medication;
SELECT count(*) AS dispensing_rows_unreferenced FROM pharmacy.dispensing d
WHERE NOT EXISTS (SELECT 1 FROM pharmacy.prescription p WHERE p.dispenseid = d.dispenseid);
SELECT max(rows) AS most_prescriptions_per_dispensing
FROM (SELECT count(*) rows FROM pharmacy.prescription WHERE dispenseid IS NOT NULL GROUP BY dispenseid) g;
SELECT count(*) FILTER (WHERE membership = 0) AS uncategorized,
       count(*) FILTER (WHERE membership > 1) AS overlaps
FROM (
    SELECT (r.medicationcode IS NOT NULL)::int + (f.medicationcode IS NOT NULL)::int
           + (s.medicationcode IS NOT NULL)::int AS membership
    FROM pharmacy.medication m LEFT JOIN pharmacy.regularmed r USING (medicationcode)
    LEFT JOIN pharmacy.fridgemed f USING (medicationcode) LEFT JOIN pharmacy.specialmed s USING (medicationcode)
) memberships;
