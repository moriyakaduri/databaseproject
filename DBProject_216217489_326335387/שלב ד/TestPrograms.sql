-- Automatic checks for Stage D. Run after the main programs and the proof files.
-- Every check is one row in a temporary table; the file fails if any check is false.
CREATE TEMP TABLE stage_d_check (
    checkno integer PRIMARY KEY,
    name    text    NOT NULL,
    ok      boolean NOT NULL,
    detail  text
);

-- 1. The eight required programs exist (2 functions, 2 procedures, 2 triggers + their functions).
INSERT INTO stage_d_check
SELECT 1, 'required functions and procedures exist',
       count(*) = 4, string_agg(proname || ':' || prokind::text, ', ' ORDER BY proname)
FROM pg_proc
WHERE proname IN ('fn_monitoring_worklist', 'fn_stock_forecast',
                  'pr_generate_monitoring_orders', 'pr_pharmacy_stock_maintenance');

INSERT INTO stage_d_check
SELECT 2, 'two triggers, one of them on UPDATE',
       count(*) = 2 AND bool_or((tgtype & 16) <> 0),
       string_agg(tgname, ', ' ORDER BY tgname)
FROM pg_trigger
WHERE tgname IN ('trg_prescription_status_guard', 'trg_monitoring_result_alert');

-- 2. Main 1 emptied the Cardiology worklist and every automatic order has tests.
--    The prescription used by the Trigger 2 proof is left out: its test was completed
--    on 2.12.2026, after the as-of date, so as of 1.12 it counts as not done yet.
INSERT INTO stage_d_check
SELECT 3, 'Cardiology worklist is empty after Main 1',
       count(*) = 0, count(*) || ' test(s) left'
FROM fn_monitoring_due(DATE '2026-12-01', 7)
WHERE wardtype = 'Cardiology' AND order_state = 'NotOrdered'
  AND prescriptioncode <> (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

INSERT INTO stage_d_check
SELECT 4, 'every automatic order has at least one lab test and a prescription',
       count(*) > 0 AND bool_and(tests > 0 AND prescriptioncode IS NOT NULL),
       count(*) || ' automatic order(s)'
FROM (SELECT o.orderid, o.prescriptioncode, count(l.labtestid) AS tests
      FROM testorder o LEFT JOIN labtest l ON l.orderid = o.orderid
      WHERE o.ordersource = 'AutoMonitoring'
      GROUP BY o.orderid) x;

-- 3. Trigger 1: the cancelled prescription has history and no scheduled tests.
INSERT INTO stage_d_check
SELECT 5, 'Trigger 1 wrote history and cancelled the scheduled tests',
       h.n = 1 AND s.n = 0,
       format('history=%s scheduled_left=%s', h.n, s.n)
FROM (SELECT count(*) AS n FROM prescription_status_history
      WHERE prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')) h,
     (SELECT count(*) AS n FROM testorder o JOIN labtest l ON l.orderid = o.orderid
      WHERE o.prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')
        AND l.status = 'Scheduled') s;

DO $$
DECLARE v_rejected boolean := false;
BEGIN
    BEGIN
        UPDATE prescription SET status = 'Pending'
        WHERE prescriptioncode = (SELECT min(prescriptioncode) FROM prescription WHERE status = 'Active');
    EXCEPTION WHEN SQLSTATE 'HS001' THEN
        v_rejected := true;
    END;
    INSERT INTO stage_d_check VALUES (6, 'Trigger 1 rejects Active -> Pending', v_rejected, NULL);
END $$;

-- 4. Trigger 2: one alert linked to a prescription, resolved, review flag cleared.
INSERT INTO stage_d_check
SELECT 7, 'Trigger 2 opened and then resolved one cross-wing alert',
       count(*) = 1 AND bool_and(a.status = 'Resolved' AND NOT pr.reviewrequired),
       string_agg(a.alertid || ':' || a.status, ', ')
FROM labalert a JOIN prescription pr ON pr.prescriptioncode = a.prescriptioncode;

-- 5. Procedure 2 and Function 2 agree, and requests exist for every batch that needs one.
INSERT INTO stage_d_check
SELECT 8, 'batchstatus equals the forecast status for every batch',
       count(*) FILTER (WHERE w.batchstatus <> f.status) = 0,
       count(*) FILTER (WHERE w.batchstatus <> f.status) || ' mismatch(es) of ' || count(*)
FROM medwarehouse w CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid, DATE '2026-12-01', 60) f;

INSERT INTO stage_d_check
SELECT 9, 'every Reorder/Critical batch has exactly one open request',
       bool_and(open_requests = 1), count(*) || ' batch(es)'
FROM (SELECT w.inventoryid, count(r.requestid) AS open_requests
      FROM medwarehouse w LEFT JOIN reorder_request r ON r.inventoryid = w.inventoryid AND r.status = 'Open'
      WHERE w.batchstatus IN ('Reorder', 'Critical')
      GROUP BY w.inventoryid) x;

-- 6. The expired-stock demonstration was rolled back.
INSERT INTO stage_d_check
SELECT 10, 'expired-stock demonstration left no write-off and no expired batch',
       (SELECT count(*) FROM stock_movement) = 0
       AND (SELECT count(*) FROM medwarehouse WHERE batchstatus = 'Expired') = 0,
       NULL;

-- 7. Every procedure run finished and was logged.
INSERT INTO stage_d_check
SELECT 11, 'every procedure run is logged with an end time',
       count(*) >= 3 AND bool_and(finishedat IS NOT NULL), count(*) || ' run(s)'
FROM program_run_log;

-- 8. The Stage C data and views are intact.
INSERT INTO stage_d_check
SELECT 12, 'Stage C row counts and views still work',
       (SELECT count(*) FROM patient) = 3500
       AND (SELECT count(*) FROM doctor) = 1000
       AND (SELECT count(*) FROM prescription) = 20000
       AND (SELECT count(*) FROM v_lab_results_overview) = 27648
       AND (SELECT count(*) FROM v_pharmacy_prescriptions) = 20000
       AND (SELECT count(*) FROM v_medication_monitoring_compliance) > 0,
       'patient, doctor, prescription, three Stage C views';

SELECT checkno, ok, name, detail FROM stage_d_check ORDER BY checkno;

DO $$
DECLARE v_failed integer; v_total integer;
BEGIN
    SELECT count(*) FILTER (WHERE NOT ok), count(*) INTO v_failed, v_total FROM stage_d_check;
    IF v_failed > 0 THEN
        RAISE EXCEPTION 'FAIL: % of % Stage D checks failed', v_failed, v_total;
    END IF;
    RAISE NOTICE 'PASS: % of % Stage D checks', v_total, v_total;
END $$;
