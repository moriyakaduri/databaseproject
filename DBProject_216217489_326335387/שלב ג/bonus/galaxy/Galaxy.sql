-- Integration Galaxy (bonus B16): the integrated hospital as one graph.
-- Read-only: every section is a single SELECT. Nothing is created, changed or deleted.
-- Run on hospital_integrated. In pgAdmin select one section (from its -- @ line to its ;) and press Execute.
--
-- Graph nodes ("entities") and their world of origin:
--   P:<patientid>       patient          lab when wardid IS NULL, pharmacy when it arrived with a ward (Integrate.sql)
--   D:<doctorid>        doctor           lab when nationalid IS NULL, pharmacy when it arrived with a national ID
--   T:<testtypeid>      test type        lab
--   M:<medicationcode>  medication       pharmacy
--   W:<wardid>          ward             pharmacy
--   I:<ingredientid>    active ingredient  created by the integration
-- Graph edges ("links") and the world that created them:
--   lab          patient-test type and patient-doctor through the laboratory's own orders
--   pharmacy     patient-doctor and patient-medication through prescriptions, patient-ward
--   integration  medication-ingredient, ingredient-test type (monitoringrule),
--                pharmacy patient-test type through orders that carry a prescriptioncode

-- @g1 Before the integration: two worlds with nothing in common
WITH worlds(entity, ord, from_lab, from_pharmacy, in_both_worlds, created_by_integration) AS (
    SELECT 'patients', 1,
           count(*) FILTER (WHERE wardid IS NULL),
           count(*) FILTER (WHERE wardid IS NOT NULL),
           count(*) FILTER (WHERE EXISTS (SELECT 1 FROM testorder o WHERE o.patientid = p.patientid AND o.prescriptioncode IS NULL)
                              AND EXISTS (SELECT 1 FROM prescription r WHERE r.patientid = p.patientid)),
           0
    FROM patient p
    UNION ALL
    SELECT 'doctors', 2,
           count(*) FILTER (WHERE nationalid IS NULL),
           count(*) FILTER (WHERE nationalid IS NOT NULL),
           count(*) FILTER (WHERE EXISTS (SELECT 1 FROM testorder o WHERE o.doctorid = d.doctorid AND o.prescriptioncode IS NULL)
                              AND EXISTS (SELECT 1 FROM prescription r WHERE r.doctorid = d.doctorid)),
           0
    FROM doctor d
    UNION ALL SELECT 'test types', 3, count(*), 0, 0, 0 FROM testtype
    UNION ALL SELECT 'medications', 4, 0, count(*), 0, 0 FROM medication
    UNION ALL SELECT 'wards', 5, 0, count(*), 0, 0 FROM ward
    UNION ALL SELECT 'active ingredients', 6, 0, 0, 0, count(*) FROM activeingredient
)
SELECT entity, from_lab, from_pharmacy, in_both_worlds, created_by_integration
FROM worlds ORDER BY ord;

-- @g2 The bridge layer that the integration built between the two worlds
SELECT bridge, links, built_by
FROM (VALUES
    (1, 'medication -> active ingredient',
        (SELECT count(*) FROM medication WHERE ingredientid IS NOT NULL), 'IntegrationData.sql: activeingredient'),
    (2, 'active ingredient -> test type (monitoring rule)',
        (SELECT count(*) FROM monitoringrule), 'IntegrationData.sql: monitoringrule'),
    (3, 'prescription -> test order',
        (SELECT count(*) FROM testorder WHERE prescriptioncode IS NOT NULL), 'testorder.prescriptioncode'),
    (4, 'lab tests ordered for pharmacy patients',
        (SELECT count(*) FROM labtest l JOIN testorder o USING (orderid) WHERE o.prescriptioncode IS NOT NULL), 'labtest via the new orders'),
    (5, 'distinct pharmacy patient -> test type pairs',
        (SELECT count(DISTINCT (o.patientid, l.testtypeid)) FROM labtest l JOIN testorder o USING (orderid)
         WHERE o.prescriptioncode IS NOT NULL), 'graph edges of the integration'),
    (6, 'gateway test types used by both worlds',
        (SELECT count(DISTINCT l.testtypeid) FROM labtest l JOIN testorder o USING (orderid) WHERE o.prescriptioncode IS NOT NULL),
        'lab test types shared after the integration'),
    (7, 'open alerts on abnormal monitoring results',
        (SELECT count(*) FROM v_medication_monitoring_compliance v
         JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'), 'v_medication_monitoring_compliance + labalert')
) AS b(ord, bridge, links, built_by)
ORDER BY ord;

-- @g3 Proof by graph search (WITH RECURSIVE): what one patient can reach before and after
WITH RECURSIVE
nodes(node, world) AS (
    SELECT 'P:' || patientid, CASE WHEN wardid IS NULL THEN 'lab' ELSE 'pharmacy' END FROM patient
    UNION ALL SELECT 'D:' || doctorid, CASE WHEN nationalid IS NULL THEN 'lab' ELSE 'pharmacy' END FROM doctor
    UNION ALL SELECT 'T:' || testtypeid, 'lab' FROM testtype
    UNION ALL SELECT 'M:' || medicationcode, 'pharmacy' FROM medication
    UNION ALL SELECT 'W:' || wardid, 'pharmacy' FROM ward
    UNION ALL SELECT 'I:' || ingredientid, 'integration' FROM activeingredient
),
links(a, b, world) AS (
    SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'lab' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'lab' FROM testorder WHERE prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'M:' || medicationcode, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'W:' || wardid, 'pharmacy' FROM patient WHERE wardid IS NOT NULL
    UNION SELECT 'M:' || medicationcode, 'I:' || ingredientid, 'integration' FROM medication
    UNION SELECT 'I:' || ingredientid, 'T:' || testtypeid, 'integration' FROM monitoringrule
    UNION SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'integration' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NOT NULL
),
edges(src, dst, world) AS (SELECT a, b, world FROM links UNION ALL SELECT b, a, world FROM links),
lab_before(node) AS (
    SELECT 'P:17'
    UNION SELECT e.dst FROM lab_before r JOIN edges e ON e.src = r.node WHERE e.world <> 'integration'
),
lab_after(node) AS (
    SELECT 'P:17'
    UNION SELECT e.dst FROM lab_after r JOIN edges e ON e.src = r.node
),
pharmacy_before(node) AS (
    SELECT 'P:3001'
    UNION SELECT e.dst FROM pharmacy_before r JOIN edges e ON e.src = r.node WHERE e.world <> 'integration'
),
pharmacy_after(node) AS (
    SELECT 'P:3001'
    UNION SELECT e.dst FROM pharmacy_after r JOIN edges e ON e.src = r.node
),
linked(node) AS (SELECT DISTINCT src FROM edges),
reached(ord, scenario, node) AS (
    SELECT 1, 'before - from lab patient Uri Cohen (P:17)', node FROM lab_before
    UNION ALL SELECT 2, 'before - from pharmacy patient Shira Kadosh (P:3001)', node FROM pharmacy_before
    UNION ALL SELECT 3, 'after - from lab patient Uri Cohen (P:17)', node FROM lab_after
    UNION ALL SELECT 4, 'after - from pharmacy patient Shira Kadosh (P:3001)', node FROM pharmacy_after
    UNION ALL SELECT 5, 'never linked - entities with no link in either world', n.node
    FROM nodes n WHERE NOT EXISTS (SELECT 1 FROM linked l WHERE l.node = n.node)
)
SELECT r.scenario,
       count(*) FILTER (WHERE n.world = 'lab') AS lab_entities,
       count(*) FILTER (WHERE n.world = 'pharmacy') AS pharmacy_entities,
       count(*) FILTER (WHERE n.world = 'integration') AS integration_entities,
       count(*) AS reached,
       (SELECT count(*) FROM linked) AS linked_entities,
       CASE WHEN r.ord < 5 THEN round(100.0 * count(*) / (SELECT count(*) FROM linked), 1) END AS pct_of_linked
FROM reached r JOIN nodes n USING (node)
GROUP BY r.ord, r.scenario
ORDER BY r.ord;

-- @g4 Degrees of separation after the integration: hops from Uri Cohen (P:17) to every entity
WITH RECURSIVE
nodes(node, kind, world) AS (
    SELECT 'P:' || patientid, 'patient', CASE WHEN wardid IS NULL THEN 'lab' ELSE 'pharmacy' END FROM patient
    UNION ALL SELECT 'D:' || doctorid, 'doctor', CASE WHEN nationalid IS NULL THEN 'lab' ELSE 'pharmacy' END FROM doctor
    UNION ALL SELECT 'T:' || testtypeid, 'test type', 'lab' FROM testtype
    UNION ALL SELECT 'M:' || medicationcode, 'medication', 'pharmacy' FROM medication
    UNION ALL SELECT 'W:' || wardid, 'ward', 'pharmacy' FROM ward
    UNION ALL SELECT 'I:' || ingredientid, 'active ingredient', 'integration' FROM activeingredient
),
links(a, b, world) AS (
    SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'lab' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'lab' FROM testorder WHERE prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'M:' || medicationcode, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'W:' || wardid, 'pharmacy' FROM patient WHERE wardid IS NOT NULL
    UNION SELECT 'M:' || medicationcode, 'I:' || ingredientid, 'integration' FROM medication
    UNION SELECT 'I:' || ingredientid, 'T:' || testtypeid, 'integration' FROM monitoringrule
    UNION SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'integration' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NOT NULL
),
edges(src, dst) AS (SELECT a, b FROM links UNION ALL SELECT b, a FROM links),
walk(node, hops) AS (
    SELECT 'P:17', 0
    UNION SELECT e.dst, w.hops + 1 FROM walk w JOIN edges e ON e.src = w.node WHERE w.hops < 8
),
dist AS (SELECT node, min(hops) AS hops FROM walk GROUP BY node)
SELECT n.world, n.kind,
       count(*) AS entities,
       count(d.node) AS reachable,
       min(d.hops) AS nearest_hops,
       max(d.hops) AS farthest_hops,
       round(avg(d.hops), 2) AS avg_hops
FROM nodes n LEFT JOIN dist d USING (node)
GROUP BY n.world, n.kind
ORDER BY array_position(ARRAY['lab', 'integration', 'pharmacy'], n.world), avg_hops;

-- @g5 Shortest path between any two entities (change the two keys in params)
WITH RECURSIVE
params(source, target) AS (VALUES ('P:17', 'M:1201')),
nodes(node, kind, world, label) AS (
    SELECT 'P:' || patientid, 'patient', CASE WHEN wardid IS NULL THEN 'lab' ELSE 'pharmacy' END, firstname || ' ' || lastname FROM patient
    UNION ALL SELECT 'D:' || doctorid, 'doctor', CASE WHEN nationalid IS NULL THEN 'lab' ELSE 'pharmacy' END, 'Dr. ' || firstname || ' ' || lastname FROM doctor
    UNION ALL SELECT 'T:' || testtypeid, 'test type', 'lab', testcode || ' - ' || testname FROM testtype
    UNION ALL SELECT 'M:' || medicationcode, 'medication', 'pharmacy', medname FROM medication
    UNION ALL SELECT 'W:' || wardid, 'ward', 'pharmacy', wardtype || ' ward' FROM ward
    UNION ALL SELECT 'I:' || ingredientid, 'active ingredient', 'integration', ingredientname FROM activeingredient
),
links(a, b, world) AS (
    SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'lab' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'lab' FROM testorder WHERE prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'M:' || medicationcode, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'W:' || wardid, 'pharmacy' FROM patient WHERE wardid IS NOT NULL
    UNION SELECT 'M:' || medicationcode, 'I:' || ingredientid, 'integration' FROM medication
    UNION SELECT 'I:' || ingredientid, 'T:' || testtypeid, 'integration' FROM monitoringrule
    UNION SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'integration' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NOT NULL
),
edges(src, dst, world) AS (SELECT a, b, world FROM links UNION ALL SELECT b, a, world FROM links),
walk(node, hops) AS (
    SELECT source, 0 FROM params
    UNION SELECT e.dst, w.hops + 1 FROM walk w JOIN edges e ON e.src = w.node WHERE w.hops < 8
),
dist AS (SELECT node, min(hops) AS hops FROM walk GROUP BY node),
-- The edges that lead one hop closer to the source form the shortest-path graph.
back(src, dst) AS MATERIALIZED (
    SELECT e.src, e.dst
    FROM edges e
    JOIN dist a ON a.node = e.src
    JOIN dist b ON b.node = e.dst AND b.hops = a.hops - 1
),
-- Walk back from the target, always to the smallest neighbour one hop closer to the source.
path(node, hops) AS (
    SELECT p.target, d.hops FROM params p JOIN dist d ON d.node = p.target
    UNION ALL
    SELECT (SELECT min(b.dst COLLATE "C") FROM back b WHERE b.src = p.node) COLLATE "default", p.hops - 1
    FROM path p
    WHERE p.hops > 0
)
SELECT s.hops AS step,
       CASE n.kind WHEN 'patient' THEN '👤 ' WHEN 'doctor' THEN '🩺 ' WHEN 'test type' THEN '🧪 '
                   WHEN 'medication' THEN '💊 ' WHEN 'ward' THEN '🏥 ' ELSE '⚗️ ' END || n.label AS entity,
       s.node AS key, n.kind, n.world,
       (SELECT e.world FROM edges e WHERE e.src = s.previous AND e.dst = s.node LIMIT 1) AS link_from_previous
FROM (SELECT node, hops, lag(node) OVER (ORDER BY hops) AS previous FROM path) s
JOIN nodes n USING (node)
ORDER BY s.hops;

-- @g6 The gateway test types: the only places where the two worlds meet
SELECT t.testcode, t.testname,
       count(DISTINCT o.patientid) FILTER (WHERE o.prescriptioncode IS NULL) AS lab_patients,
       count(DISTINCT o.patientid) FILTER (WHERE o.prescriptioncode IS NOT NULL) AS pharmacy_patients,
       (SELECT string_agg(a.ingredientname, ', ' ORDER BY a.ingredientname)
        FROM monitoringrule r JOIN activeingredient a USING (ingredientid)
        WHERE r.testtypeid = t.testtypeid) AS monitored_ingredients,
       (SELECT count(*) FROM v_medication_monitoring_compliance v
        JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'
        WHERE v.testcode = t.testcode) AS open_alerts,
       repeat('█', (count(DISTINCT o.patientid) FILTER (WHERE o.prescriptioncode IS NOT NULL) / 10)::int) AS pharmacy_patients_bar
FROM testtype t
JOIN labtest l USING (testtypeid)
JOIN testorder o USING (orderid)
WHERE t.testtypeid IN (SELECT testtypeid FROM monitoringrule)
GROUP BY t.testtypeid, t.testcode, t.testname
ORDER BY pharmacy_patients DESC, t.testcode;

-- @g7 The graph that the 3D page draws: entities and links per world
WITH
links(a, b, world) AS (
    SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'lab' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'lab' FROM testorder WHERE prescriptioncode IS NULL
    UNION SELECT 'P:' || patientid, 'D:' || doctorid, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'M:' || medicationcode, 'pharmacy' FROM prescription
    UNION SELECT 'P:' || patientid, 'W:' || wardid, 'pharmacy' FROM patient WHERE wardid IS NOT NULL
    UNION SELECT 'M:' || medicationcode, 'I:' || ingredientid, 'integration' FROM medication
    UNION SELECT 'I:' || ingredientid, 'T:' || testtypeid, 'integration' FROM monitoringrule
    UNION SELECT 'P:' || o.patientid, 'T:' || l.testtypeid, 'integration' FROM testorder o JOIN labtest l USING (orderid) WHERE o.prescriptioncode IS NOT NULL
)
SELECT world, count(*) AS links
FROM links
GROUP BY world
ORDER BY array_position(ARRAY['lab', 'pharmacy', 'integration'], world);
