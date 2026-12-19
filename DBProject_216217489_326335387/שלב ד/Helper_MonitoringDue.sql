-- Helper program (not one of the eight required programs).
-- fn_monitoring_due returns every monitoring test that an active prescription
-- needs by a given date and that has no result yet. Function 1 and Procedure 1
-- both read from it, so the rule "what is due" is written once.
--
-- A test is due when:
--   the prescription is Active and was issued on or before p_as_of,
--   its active ingredient has a monitoring rule (activeingredient -> monitoringrule -> testtype),
--   the due date (dateissued + maxdaysafterprescription) is no later than p_as_of + p_horizon_days,
--   and no result of that test type, linked to the prescription, arrived inside the window.
-- order_state tells whether a Scheduled or InProgress test of that type is already linked to the prescription.
CREATE OR REPLACE FUNCTION fn_monitoring_due(p_as_of date, p_horizon_days integer DEFAULT 7)
RETURNS TABLE (
    prescriptioncode integer,
    patientid        integer,
    doctorid         integer,
    patient_name     text,
    wardtype         varchar,
    ingredientname   varchar,
    testtypeid       integer,
    testcode         varchar,
    dateissued       date,
    due_date         date,
    days_overdue     integer,
    order_state      text
)
LANGUAGE sql
STABLE
AS $$
SELECT pr.prescriptioncode,
       pr.patientid,
       pr.doctorid,
       concat_ws(' ', p.firstname, p.lastname),
       w.wardtype,
       a.ingredientname,
       r.testtypeid,
       t.testcode,
       pr.dateissued,
       pr.dateissued + r.maxdaysafterprescription,
       p_as_of - (pr.dateissued + r.maxdaysafterprescription),
       CASE WHEN EXISTS (
                SELECT 1
                FROM testorder o
                JOIN labtest l ON l.orderid = o.orderid
                WHERE o.prescriptioncode = pr.prescriptioncode
                  AND l.testtypeid = r.testtypeid
                  AND l.status IN ('Scheduled', 'InProgress'))
            THEN 'Ordered' ELSE 'NotOrdered' END
FROM prescription pr
JOIN patient p ON p.patientid = pr.patientid
LEFT JOIN ward w ON w.wardid = p.wardid
JOIN medication m ON m.medicationcode = pr.medicationcode
JOIN activeingredient a ON a.ingredientid = m.ingredientid
JOIN monitoringrule r ON r.ingredientid = a.ingredientid
JOIN testtype t ON t.testtypeid = r.testtypeid
WHERE pr.status = 'Active'
  AND pr.dateissued <= p_as_of
  AND pr.dateissued + r.maxdaysafterprescription <= p_as_of + p_horizon_days
  AND NOT EXISTS (
        SELECT 1
        FROM testorder o
        JOIN labtest l ON l.orderid = o.orderid
        JOIN testresult res ON res.labtestid = l.labtestid
        WHERE o.prescriptioncode = pr.prescriptioncode
          AND o.patientid = pr.patientid
          AND l.testtypeid = r.testtypeid
          AND res.resultedat >= pr.dateissued
          AND res.resultedat < pr.dateissued + r.maxdaysafterprescription + 1
          AND res.resultedat < p_as_of + 1)
$$;

COMMENT ON FUNCTION fn_monitoring_due(date, integer) IS
    'Stage D helper: monitoring tests due by p_as_of + p_horizon_days with no result yet.';
