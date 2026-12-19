-- Read-only queries behind the Stage C visual bonus (B11-B15).
-- Every query returns one JSON document. Nothing in the database is changed.
-- Run: python3 extract_data.py <database>   (uses psql and the usual PG* environment variables)

-- @schema
SELECT json_agg(t ORDER BY t.name) FROM (
    SELECT c.relname AS name,
           (SELECT count(*) FROM pg_attribute a WHERE a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped) AS columns,
           c.reltuples::bigint AS approx_rows,
           (SELECT json_agg(json_build_object('column', a.attname, 'type', format_type(a.atttypid, a.atttypmod),
                                              'notnull', a.attnotnull) ORDER BY a.attnum)
            FROM pg_attribute a WHERE a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped) AS cols,
           (SELECT json_agg(json_build_object('name', k.conname,
                    'columns', (SELECT json_agg(a.attname) FROM unnest(k.conkey) u(n) JOIN pg_attribute a ON a.attrelid = k.conrelid AND a.attnum = u.n),
                    'references', k.confrelid::regclass::text) ORDER BY k.conname)
            FROM pg_constraint k WHERE k.conrelid = c.oid AND k.contype = 'f') AS fks,
           (SELECT json_agg(a.attname) FROM pg_constraint k CROSS JOIN unnest(k.conkey) u(n)
            JOIN pg_attribute a ON a.attrelid = k.conrelid AND a.attnum = u.n
            WHERE k.conrelid = c.oid AND k.contype = 'p') AS pk
    FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relkind = 'r'
) t;

-- @counts
SELECT json_object_agg(t, n) FROM (
    SELECT 'activeingredient' t, count(*) n FROM activeingredient UNION ALL
    SELECT 'dispensing', count(*) FROM dispensing UNION ALL
    SELECT 'doctor', count(*) FROM doctor UNION ALL
    SELECT 'drawn_from', count(*) FROM drawn_from UNION ALL
    SELECT 'fridgemed', count(*) FROM fridgemed UNION ALL
    SELECT 'labalert', count(*) FROM labalert UNION ALL
    SELECT 'labtechnician', count(*) FROM labtechnician UNION ALL
    SELECT 'labtest', count(*) FROM labtest UNION ALL
    SELECT 'medication', count(*) FROM medication UNION ALL
    SELECT 'medwarehouse', count(*) FROM medwarehouse UNION ALL
    SELECT 'monitoringrule', count(*) FROM monitoringrule UNION ALL
    SELECT 'patient', count(*) FROM patient UNION ALL
    SELECT 'prescription', count(*) FROM prescription UNION ALL
    SELECT 'regularmed', count(*) FROM regularmed UNION ALL
    SELECT 'specialmed', count(*) FROM specialmed UNION ALL
    SELECT 'testorder', count(*) FROM testorder UNION ALL
    SELECT 'testresult', count(*) FROM testresult UNION ALL
    SELECT 'testtype', count(*) FROM testtype UNION ALL
    SELECT 'ward', count(*) FROM ward
) x;

-- @sankey
-- One unit = one monitoring requirement (prescription x required test), from v_medication_monitoring_compliance.
SELECT json_agg(x) FROM (
    SELECT CASE WHEN ingredientname IN (SELECT ingredientname FROM v_medication_monitoring_compliance
                                        GROUP BY 1 ORDER BY count(*) DESC, 1 LIMIT 6)
                THEN ingredientname ELSE 'other' END AS ingredient,
           monitoring_status AS status,
           CASE WHEN monitoring_status <> 'Completed' THEN NULL
                WHEN isabnormal THEN 'Abnormal' ELSE 'Normal' END AS result,
           CASE WHEN isabnormal IS NOT TRUE THEN NULL
                WHEN EXISTS (SELECT 1 FROM labalert a WHERE a.resultid = m.resultid AND a.status = 'Open') THEN 'Open alert'
                ELSE 'No open alert' END AS alert,
           count(*) AS n
    FROM v_medication_monitoring_compliance m
    GROUP BY 1, 2, 3, 4
) x;

-- @ward_month
SELECT json_agg(x ORDER BY x.wardtype, x.month) FROM (
    SELECT wardtype, to_char(month, 'YYYY-MM') AS month, sum(prescriptions)::int AS prescriptions,
           round(100.0 * sum(prescriptions * completed_pct / 100) / sum(prescriptions), 1) AS completed_pct
    FROM v_ward_month_pharmacy_stats
    WHERE month < DATE '2026-12-01'
    GROUP BY wardtype, month
) x;

-- @compliance
SELECT json_agg(x ORDER BY x.wardtype, x.ingredientname) FROM (
    SELECT wardtype, ingredientname,
           count(*) FILTER (WHERE monitoring_status IN ('Completed', 'Overdue')) AS due,
           count(*) FILTER (WHERE monitoring_status = 'Completed') AS completed
    FROM v_medication_monitoring_compliance
    GROUP BY 1, 2
) x;

-- @lab_monthly
SELECT json_agg(x ORDER BY x.month, x.category) FROM (
    SELECT to_char(month, 'YYYY-MM') AS month, category, results, avg_hours, abnormal_pct
    FROM v_lab_monthly_stats
) x;

-- @patient
SELECT json_build_object(
    'patient', (SELECT json_build_object('patientid', p.patientid, 'name', concat_ws(' ', p.firstname, p.lastname),
                                         'ward', w.wardtype, 'dateofbirth', p.dateofbirth)
                FROM patient p LEFT JOIN ward w USING (wardid) WHERE p.patientid = 3297),
    'prescriptions', (SELECT json_agg(json_build_object(
                          'code', pr.prescriptioncode, 'issued', pr.dateissued, 'status', pr.status,
                          'medname', m.medname, 'ingredient', a.ingredientname,
                          'dispensed', ds.dispensedate, 'dispensestatus', ds.dispensestatus) ORDER BY pr.dateissued, pr.prescriptioncode)
                      FROM prescription pr JOIN medication m USING (medicationcode)
                      JOIN activeingredient a USING (ingredientid)
                      LEFT JOIN dispensing ds USING (dispenseid)
                      WHERE pr.patientid = 3297),
    'monitoring', (SELECT json_agg(json_build_object(
                       'code', prescriptioncode, 'ingredient', ingredientname, 'test', testcode,
                       'issued', dateissued, 'due', due_date, 'status', monitoring_status,
                       'resulted', resultedat::date, 'abnormal', isabnormal) ORDER BY dateissued, testcode)
                   FROM v_medication_monitoring_compliance WHERE patientid = 3297),
    'results', (SELECT json_agg(json_build_object(
                    'date', resultedat::date, 'test', testcode, 'value', numericvalue, 'unit', unit,
                    'abnormal', isabnormal, 'open_alerts', open_alerts) ORDER BY resultedat)
                FROM v_lab_results_overview WHERE patientid = 3297)
);
