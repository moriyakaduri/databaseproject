-- Main program 1: the lab's monitoring run for one ward (Cardiology).
-- Calls Function 1 (fn_monitoring_worklist) and Procedure 1 (pr_generate_monitoring_orders):
--   step 1  the function returns a REF CURSOR; the program reads it and prints the 10 most overdue tests,
--   step 2  the procedure opens lab orders for up to 150 prescriptions of the ward,
--   step 3  the function is called again to show how much of the worklist is left.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the new orders in Data Output.
DO $$
DECLARE
    c_as_of      CONSTANT date    := DATE '2026-12-01';
    c_ward       CONSTANT varchar := 'Cardiology';
    c_max_orders CONSTANT integer := 150;
    v_cursor  refcursor;
    v_item    record;
    v_before  integer := 0;
    v_after   integer := 0;
    v_orders  integer;
    v_tests   integer;
    v_skipped integer;
BEGIN
    RAISE NOTICE '=== Main 1: lab monitoring run for % as of % ===', c_ward, c_as_of;

    -- Step 1: Function 1 -> REF CURSOR
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_before');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_before := v_before + 1;
        IF v_before <= 10 THEN
            RAISE NOTICE '%. prescription % | % | % -> % | due % | % days late | %',
                v_before, v_item.prescriptioncode, v_item.patient_name, v_item.ingredientname,
                v_item.testcode, v_item.due_date, v_item.days_overdue, v_item.suggested_priority;
        END IF;
    END LOOP;
    CLOSE v_cursor;
    RAISE NOTICE 'Tests waiting to be ordered: %', v_before;

    -- Step 2: Procedure 1
    CALL pr_generate_monitoring_orders(c_as_of, c_max_orders, c_ward, v_orders, v_tests, v_skipped);

    -- Step 3: Function 1 again
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_after');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_after := v_after + 1;
    END LOOP;
    CLOSE v_cursor;

    RAISE NOTICE 'Before: % | orders opened: % | tests scheduled: % | skipped: % | after: %',
        v_before, v_orders, v_tests, v_skipped, v_after;

    IF v_before - v_after <> v_tests THEN
        RAISE WARNING 'Expected the worklist to shrink by %, it shrank by %', v_tests, v_before - v_after;
    ELSE
        RAISE NOTICE 'Check passed: the worklist shrank by exactly the number of scheduled tests.';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 1 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the automatic orders and their tests.
SELECT o.orderid, o.priority, o.prescriptioncode, o.patientid,
       string_agg(t.testcode, ', ' ORDER BY t.testcode) AS tests,
       min(l.scheduledat) AS scheduled_for, o.notes
FROM testorder o
JOIN labtest l  ON l.orderid = o.orderid
JOIN testtype t ON t.testtypeid = l.testtypeid
WHERE o.ordersource = 'AutoMonitoring'
GROUP BY o.orderid
ORDER BY o.orderid
LIMIT 20;
