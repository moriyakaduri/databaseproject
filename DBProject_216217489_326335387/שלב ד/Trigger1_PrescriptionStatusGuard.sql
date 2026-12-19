-- Trigger 1 (BEFORE UPDATE): trg_prescription_status_guard on prescription
-- A prescription moves through a fixed life cycle:
--     Pending -> Active -> Completed
--     Pending -> Cancelled,  Active -> Cancelled
-- Completed and Cancelled are final. The trigger:
--   1. rejects any other change with an exception (custom SQLSTATE HS001),
--   2. stamps statuschangedat and writes a row to prescription_status_history,
--   3. when a prescription is cancelled, cancels its monitoring lab tests that
--      have not started yet, and clears the pharmacist review flag.
--
-- Programming elements: trigger function, OLD/NEW records, TG_OP, FOREACH over an
-- array, IF/CASE branches, RAISE EXCEPTION with custom ERRCODE and HINT,
-- DML on two other tables, GET DIAGNOSTICS.
CREATE OR REPLACE FUNCTION trg_fn_prescription_status_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_allowed   text[];
    v_next      text;
    v_is_legal  boolean := false;
    v_cancelled integer := 0;
BEGIN
    v_allowed := CASE OLD.status
                     WHEN 'Pending' THEN ARRAY['Active', 'Cancelled']
                     WHEN 'Active'  THEN ARRAY['Completed', 'Cancelled']
                     ELSE ARRAY[]::text[]          -- Completed and Cancelled are final
                 END;

    FOREACH v_next IN ARRAY v_allowed LOOP
        IF v_next = NEW.status THEN
            v_is_legal := true;
            EXIT;
        END IF;
    END LOOP;

    IF NOT v_is_legal THEN
        RAISE EXCEPTION 'Illegal status change for prescription %: % -> %',
                        OLD.prescriptioncode, OLD.status, NEW.status
            USING ERRCODE = 'HS001',
                  HINT = CASE WHEN cardinality(v_allowed) = 0
                              THEN format('%s is a final status and cannot change.', OLD.status)
                              ELSE 'Allowed next status: ' || array_to_string(v_allowed, ' or ')
                         END;
    END IF;

    NEW.statuschangedat := clock_timestamp();

    INSERT INTO prescription_status_history (prescriptioncode, oldstatus, newstatus, note)
    VALUES (OLD.prescriptioncode, OLD.status, NEW.status,
            format('%s by %s', TG_OP, current_user));

    IF NEW.status = 'Cancelled' THEN
        UPDATE labtest l
        SET status = 'Cancelled'
        FROM testorder o
        WHERE l.orderid = o.orderid
          AND o.prescriptioncode = OLD.prescriptioncode
          AND l.status = 'Scheduled';
        GET DIAGNOSTICS v_cancelled = ROW_COUNT;

        NEW.reviewrequired := false;
        IF v_cancelled > 0 THEN
            RAISE NOTICE 'Prescription % cancelled: % scheduled monitoring test(s) cancelled too',
                OLD.prescriptioncode, v_cancelled;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prescription_status_guard ON prescription;
CREATE TRIGGER trg_prescription_status_guard
    BEFORE UPDATE OF status ON prescription
    FOR EACH ROW
    WHEN (OLD.status IS DISTINCT FROM NEW.status)
    EXECUTE FUNCTION trg_fn_prescription_status_guard();

COMMENT ON TRIGGER trg_prescription_status_guard ON prescription IS
    'Stage D Trigger 1: enforces the prescription life cycle, keeps history, cancels pending monitoring tests.';
