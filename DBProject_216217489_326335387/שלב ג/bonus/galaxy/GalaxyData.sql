-- Raw graph for the 3D page: the same entities and links as Galaxy.sql, as JSON.
-- Read-only. extract_data.py runs every "-- @name" query and checks it against Galaxy.sql.

-- @nodes
WITH nodes(node, kind, world, label) AS (
    SELECT 'P:' || patientid, 'patient', CASE WHEN wardid IS NULL THEN 'lab' ELSE 'pharmacy' END, firstname || ' ' || lastname FROM patient
    UNION ALL SELECT 'D:' || doctorid, 'doctor', CASE WHEN nationalid IS NULL THEN 'lab' ELSE 'pharmacy' END, 'Dr. ' || firstname || ' ' || lastname FROM doctor
    UNION ALL SELECT 'T:' || testtypeid, 'test type', 'lab', testcode || ' - ' || testname FROM testtype
    UNION ALL SELECT 'M:' || medicationcode, 'medication', 'pharmacy', medname FROM medication
    UNION ALL SELECT 'W:' || wardid, 'ward', 'pharmacy', wardtype || ' ward' FROM ward
    UNION ALL SELECT 'I:' || ingredientid, 'active ingredient', 'integration', ingredientname FROM activeingredient
)
SELECT json_agg(json_build_array(node, kind, world, label) ORDER BY node COLLATE "C") FROM nodes;

-- @links
WITH links(a, b, world) AS (
    SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'lab' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'lab' FROM testorder WHERE prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'M:' || medicationcode, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'W:' || wardid, 'pharmacy' FROM patient WHERE wardid IS NOT NULL
    UNION SELECT 'M:' || medicationcode, 'I:' || ingredientid, 'integration' FROM medication
    UNION SELECT 'I:' || ingredientid, 'T:' || testtypeid, 'integration' FROM monitoringrule
    UNION SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'integration' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NOT NULL
)
SELECT json_agg(json_build_array(a, b, world) ORDER BY a COLLATE "C", b COLLATE "C") FROM links;

-- @alerts
-- Open alerts on abnormal monitoring results (v_medication_monitoring_compliance + labalert):
-- pharmacy patient, lab test type, active ingredient, severity.
SELECT json_agg(json_build_array('P:' || v.patientid, 'T:' || t.testtypeid, 'I:' || ai.ingredientid, a.severity)
                ORDER BY a.alertid)
FROM v_medication_monitoring_compliance v
JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'
JOIN testtype t ON t.testcode = v.testcode
JOIN activeingredient ai ON ai.ingredientname = v.ingredientname;
