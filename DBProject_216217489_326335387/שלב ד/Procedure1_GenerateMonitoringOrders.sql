-- Procedure 1: pr_generate_monitoring_orders
-- Closes the loop between the two wings: for every active prescription whose drug
-- needs a blood test that nobody ordered yet, it opens a lab test order linked to
-- the prescription and schedules one lab test per missing test type.
--   * Priority follows how late the test is: more than 60 days -> STAT, late -> Urgent, due soon -> Routine.
--   * Before that, it cancels automatic tests that waited more than 30 days and never started.
--   * Every run is written to program_run_log.
--
-- Programming elements: explicit cursor with parameters (OPEN / FETCH / CLOSE),
-- RECORD, FOREACH over an array, DML (INSERT, UPDATE, RETURNING, GET DIAGNOSTICS),
-- a BEGIN ... EXCEPTION block per prescription (one bad row does not stop the run),
-- INOUT parameters, branches.
--
-- Use from SQL (pgAdmin):
--   CALL pr_generate_monitoring_orders(DATE '2026-12-01', 20, 'Cardiology', NULL, NULL, NULL);
CREATE OR REPLACE PROCEDURE pr_generate_monitoring_orders(
    p_as_of          date    DEFAULT DATE '2026-12-01',
    p_max_orders     integer DEFAULT 150,
    p_ward_type      varchar DEFAULT NULL,
    INOUT p_orders_created integer DEFAULT 0,
    INOUT p_tests_created  integer DEFAULT 0,
    INOUT p_skipped        integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    -- Explicit cursor: one row per prescription, with the missing test types as an array.
    c_due CURSOR (c_as_of date, c_ward varchar) FOR
        SELECT d.prescriptioncode,
               d.patientid,
               d.doctorid,
               max(d.days_overdue)                              AS worst_overdue,
               array_agg(d.testtypeid ORDER BY d.testcode)      AS testtypes,
               string_agg(d.testcode, ', ' ORDER BY d.testcode) AS testcodes,
               min(d.ingredientname)                            AS ingredientname
        FROM fn_monitoring_due(c_as_of, 7) d
        WHERE d.order_state = 'NotOrdered'
          AND (c_ward IS NULL OR d.wardtype = c_ward)
        GROUP BY d.prescriptioncode, d.patientid, d.doctorid
        ORDER BY worst_overdue DESC, d.prescriptioncode;

    v_rx         record;
    v_testtypeid integer;
    v_orderid    integer;
    v_priority   varchar(20);
    v_runid      integer;
    v_stale      integer;
    v_by_priority jsonb := '{"STAT": 0, "Urgent": 0, "Routine": 0}';
BEGIN
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL' USING ERRCODE = 'null_value_not_allowed';
    END IF;
    IF p_max_orders IS NULL OR p_max_orders <= 0 THEN
        RAISE EXCEPTION 'p_max_orders must be a positive number, got %', p_max_orders
            USING ERRCODE = 'invalid_parameter_value',
                  HINT = 'Example: CALL pr_generate_monitoring_orders(DATE ''2026-12-01'', 50, NULL, NULL, NULL, NULL);';
    END IF;

    p_orders_created := 0;
    p_tests_created  := 0;
    p_skipped        := 0;

    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_generate_monitoring_orders', p_as_of)
    RETURNING runid INTO v_runid;

    -- Housekeeping: automatic tests that waited more than 30 days and never started are cancelled.
    UPDATE labtest l
    SET status = 'Cancelled'
    FROM testorder o
    WHERE l.orderid = o.orderid
      AND o.ordersource = 'AutoMonitoring'
      AND l.status = 'Scheduled'
      AND l.scheduledat < p_as_of - 30;
    GET DIAGNOSTICS v_stale = ROW_COUNT;
    IF v_stale > 0 THEN
        RAISE NOTICE 'Cancelled % stale automatic test(s)', v_stale;
    END IF;

    OPEN c_due(p_as_of, p_ward_type);
    LOOP
        FETCH c_due INTO v_rx;
        EXIT WHEN NOT FOUND;
        EXIT WHEN p_orders_created >= p_max_orders;

        v_priority := CASE
                          WHEN v_rx.worst_overdue > 60 THEN 'STAT'
                          WHEN v_rx.worst_overdue > 0  THEN 'Urgent'
                          ELSE 'Routine'
                      END;

        BEGIN   -- one subtransaction per prescription
            INSERT INTO testorder (orderedat, priority, notes, patientid, doctorid, prescriptioncode, ordersource)
            VALUES (p_as_of + time '07:00',
                    v_priority,
                    format('Automatic monitoring of %s for prescription %s: %s (worst delay %s days)',
                           v_rx.ingredientname, v_rx.prescriptioncode, v_rx.testcodes, v_rx.worst_overdue),
                    v_rx.patientid,
                    v_rx.doctorid,
                    v_rx.prescriptioncode,
                    'AutoMonitoring')
            RETURNING orderid INTO v_orderid;

            FOREACH v_testtypeid IN ARRAY v_rx.testtypes LOOP
                INSERT INTO labtest (status, performedlocation, scheduledat, orderid, testtypeid)
                VALUES ('Scheduled',
                        'Central Laboratory',
                        (p_as_of + 1) + CASE v_priority WHEN 'STAT' THEN time '07:30'
                                                        WHEN 'Urgent' THEN time '09:00'
                                                        ELSE time '11:00' END,
                        v_orderid,
                        v_testtypeid);
                p_tests_created := p_tests_created + 1;
            END LOOP;

            p_orders_created := p_orders_created + 1;
            v_by_priority := jsonb_set(v_by_priority, ARRAY[v_priority],
                                       to_jsonb((v_by_priority ->> v_priority)::integer + 1));
        EXCEPTION
            WHEN foreign_key_violation OR check_violation OR not_null_violation THEN
                p_skipped := p_skipped + 1;
                RAISE NOTICE 'Skipped prescription %: % (%)', v_rx.prescriptioncode, SQLERRM, SQLSTATE;
        END;
    END LOOP;
    CLOSE c_due;

    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = p_orders_created + p_tests_created + v_stale,
        details      = format('ward=%s orders=%s tests=%s skipped=%s stale_cancelled=%s by_priority=%s',
                              coalesce(p_ward_type, 'all'), p_orders_created, p_tests_created,
                              p_skipped, v_stale, v_by_priority)
    WHERE runid = v_runid;

    RAISE NOTICE 'pr_generate_monitoring_orders: % order(s), % test(s), % skipped, priorities %',
        p_orders_created, p_tests_created, p_skipped, v_by_priority;
END;
$$;

COMMENT ON PROCEDURE pr_generate_monitoring_orders(date, integer, varchar, integer, integer, integer) IS
    'Stage D Procedure 1: opens lab orders for monitoring tests that active prescriptions still need.';
