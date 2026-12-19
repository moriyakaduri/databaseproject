-- Function 1: fn_monitoring_worklist
-- Returns a REF CURSOR with the lab's monitoring worklist: tests that active
-- prescriptions need and that nobody ordered yet, most overdue first.
--
-- Programming elements: REF CURSOR, dynamic SQL (OPEN ... FOR EXECUTE ... USING),
-- implicit cursors (SELECT INTO, FOR ... IN query LOOP), RECORD variables,
-- IF/ELSIF/CASE branches, RAISE EXCEPTION with ERRCODE and HINT.
--
-- Use from SQL (pgAdmin):
--   BEGIN;
--   SELECT fn_monitoring_worklist(DATE '2026-12-01', 'Cardiology');
--   FETCH 20 FROM monitoring_worklist;
--   COMMIT;
CREATE OR REPLACE FUNCTION fn_monitoring_worklist(
    p_as_of        date      DEFAULT DATE '2026-12-01',
    p_ward_type    varchar   DEFAULT NULL,
    p_horizon_days integer   DEFAULT 7,
    p_cursor       refcursor DEFAULT 'monitoring_worklist'
)
RETURNS refcursor
LANGUAGE plpgsql
AS $$
DECLARE
    v_ward_exists boolean;
    v_valid_wards text;
    v_bucket      record;
    v_to_order    integer := 0;
    v_ordered     integer := 0;
    v_sql         text;
BEGIN
    -- 1. Validate the parameters.
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL'
            USING ERRCODE = 'null_value_not_allowed';
    ELSIF p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 0 AND 90 THEN
        RAISE EXCEPTION 'p_horizon_days must be between 0 and 90, got %', p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    IF p_ward_type IS NOT NULL THEN
        SELECT EXISTS (SELECT 1 FROM ward WHERE wardtype = p_ward_type)
        INTO v_ward_exists;                                   -- implicit cursor
        IF NOT v_ward_exists THEN
            SELECT string_agg(DISTINCT wardtype, ', ' ORDER BY wardtype)
            INTO v_valid_wards
            FROM ward;
            RAISE EXCEPTION 'Unknown ward type "%"', p_ward_type
                USING ERRCODE = 'invalid_parameter_value',
                      HINT = 'Valid ward types: ' || v_valid_wards;
        END IF;
    END IF;

    -- 2. Summary for the person running it (implicit cursor in a FOR loop).
    FOR v_bucket IN
        SELECT CASE WHEN d.days_overdue > 0 THEN 'Overdue' ELSE 'Due within horizon' END AS bucket,
               d.order_state,
               count(*) AS tests
        FROM fn_monitoring_due(p_as_of, p_horizon_days) d
        WHERE p_ward_type IS NULL OR d.wardtype = p_ward_type
        GROUP BY 1, 2
        ORDER BY 1, 2
    LOOP
        RAISE NOTICE '  % / %: % test(s)', v_bucket.bucket, v_bucket.order_state, v_bucket.tests;
        CASE v_bucket.order_state
            WHEN 'NotOrdered' THEN v_to_order := v_to_order + v_bucket.tests;
            ELSE v_ordered := v_ordered + v_bucket.tests;
        END CASE;
    END LOOP;

    RAISE NOTICE 'Monitoring worklist as of % (%): % test(s) to order, % already ordered',
        p_as_of, coalesce(p_ward_type, 'all wards'), v_to_order, v_ordered;

    -- 3. Build the query. The ward filter is added only when a ward was given.
    v_sql := $q$
        SELECT d.prescriptioncode,
               d.patientid,
               d.patient_name,
               coalesce(d.wardtype, '-') AS wardtype,
               d.ingredientname,
               d.testcode,
               d.dateissued,
               d.due_date,
               d.days_overdue,
               CASE WHEN d.days_overdue > 60 THEN 'STAT'
                    WHEN d.days_overdue > 0  THEN 'Urgent'
                    ELSE 'Routine' END AS suggested_priority
        FROM fn_monitoring_due($1, $2) d
        WHERE d.order_state = 'NotOrdered'
    $q$;
    IF p_ward_type IS NOT NULL THEN
        v_sql := v_sql || ' AND d.wardtype = $3';
    END IF;
    v_sql := v_sql || ' ORDER BY d.days_overdue DESC, d.prescriptioncode, d.testcode';

    -- 4. Open the REF CURSOR and hand it to the caller.
    OPEN p_cursor FOR EXECUTE v_sql USING p_as_of, p_horizon_days, p_ward_type;
    RETURN p_cursor;
END;
$$;

COMMENT ON FUNCTION fn_monitoring_worklist(date, varchar, integer, refcursor) IS
    'Stage D Function 1: REF CURSOR with monitoring tests to order, most overdue first.';
