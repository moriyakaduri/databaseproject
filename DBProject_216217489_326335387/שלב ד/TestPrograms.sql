-- ====================================================================
-- [3] TestPrograms.sql: תוכנית עזר עם 12 בדיקות אוטומטיות
-- ====================================================================
-- מה הקובץ עושה
--   בודק שכל התוכניות של שלב ד קיימות ועבדו נכון
--   כל בדיקה היא שורה בטבלה זמנית, עם תוצאה עבר או נכשל
--   אם אפילו בדיקה אחת נכשלה, הקובץ זורק חריגה
-- מתי מריצים
--   אחרי שתי התוכניות הראשיות ואחרי קובצי ההוכחה
-- ====================================================================

-- Automatic checks for Stage D. Run after the main programs and the proof files.
-- Every check is one row in a temporary table; the file fails if any check is false.
-- TEMP TABLE: טבלה זמנית שנמחקת לבד כשמתנתקים מהמסד
CREATE TEMP TABLE stage_d_check (
    checkno integer PRIMARY KEY,
    name    text    NOT NULL,
    ok      boolean NOT NULL,
    detail  text
);

-- 1. The eight required programs exist (2 functions, 2 procedures, 2 triggers + their functions).
-- בדיקה 1: שתי הפונקציות ושתי הפרוצדורות קיימות במסד
INSERT INTO stage_d_check
SELECT 1, 'required functions and procedures exist',
       count(*) = 4, string_agg(proname || ':' || prokind::text, ', ' ORDER BY proname)
FROM pg_proc
WHERE proname IN ('fn_monitoring_worklist', 'fn_stock_forecast',
                  'pr_generate_monitoring_orders', 'pr_pharmacy_stock_maintenance');

-- בדיקה 2: יש שני טריגרים, ולפחות אחד מהם מופעל בזמן עדכון
INSERT INTO stage_d_check
SELECT 2, 'two triggers, one of them on UPDATE',
       count(*) = 2 AND bool_or((tgtype & 16) <> 0),
       string_agg(tgname, ', ' ORDER BY tgname)
FROM pg_trigger
WHERE tgname IN ('trg_prescription_status_guard', 'trg_monitoring_result_alert');

-- 2. Main 1 emptied the Cardiology worklist and every automatic order has tests.
--    The prescription used by the Trigger 2 proof is left out: its test was completed
--    on 2.12.2026, after the as-of date, so as of 1.12 it counts as not done yet.
-- בדיקה 3: אחרי תוכנית ראשית 1 לא נשארו בדיקות חסרות בקרדיולוגיה
INSERT INTO stage_d_check
SELECT 3, 'Cardiology worklist is empty after Main 1',
       count(*) = 0, count(*) || ' test(s) left'
FROM fn_monitoring_due(DATE '2026-12-01', 7)
WHERE wardtype = 'Cardiology' AND order_state = 'NotOrdered'
  AND prescriptioncode <> (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

-- בדיקה 4: לכל הזמנה אוטומטית יש מרשם ולפחות בדיקה אחת
INSERT INTO stage_d_check
SELECT 4, 'every automatic order has at least one lab test and a prescription',
       count(*) > 0 AND bool_and(tests > 0 AND prescriptioncode IS NOT NULL),
       count(*) || ' automatic order(s)'
FROM (SELECT o.orderid, o.prescriptioncode, count(l.labtestid) AS tests
      FROM testorder o LEFT JOIN labtest l ON l.orderid = o.orderid
      WHERE o.ordersource = 'AutoMonitoring'
      GROUP BY o.orderid) x;

-- 3. Trigger 1: the cancelled prescription has history and no scheduled tests,
--    and the prescription that Main 2 activated is in the history too.
-- בדיקה 5: טריגר 1 כתב היסטוריה וביטל את הבדיקות המתוזמנות
-- h: כמה שורות היסטוריה יש למרשם שביטלנו בקובץ ההוכחה, צריך 1
-- s: כמה בדיקות עוד מחכות למרשם הזה, צריך 0
-- m: כמה מרשמים עברו ממחכה לפעיל, צריך לפחות 1
--    את המעבר הזה עושה תוכנית ראשית 2, ולכן מריצים אותה לפני הקובץ הזה
INSERT INTO stage_d_check
SELECT 5, 'Trigger 1 wrote history and cancelled the scheduled tests',
       h.n = 1 AND s.n = 0 AND m.n >= 1,
       format('history=%s scheduled_left=%s main2_activated=%s', h.n, s.n, m.n)
FROM (SELECT count(*) AS n FROM prescription_status_history
      WHERE prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')) h,
     (SELECT count(*) AS n FROM testorder o JOIN labtest l ON l.orderid = o.orderid
      WHERE o.prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')
        AND l.status = 'Scheduled') s,
     (SELECT count(*) AS n FROM prescription_status_history
      WHERE oldstatus = 'Pending' AND newstatus = 'Active') m;

-- בדיקה 6: טריגר 1 חוסם מעבר לא חוקי ממרשם פעיל לממתין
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

-- 4. Trigger 2: Main 1 left an open alert, the proof file left a resolved one, and a
--    prescription is flagged for review exactly when it still has an alert that is not resolved.
-- בדיקה 7: טריגר 2 פתח התראה בתוכנית ראשית 1, ופתח וסגר התראה בקובץ ההוכחה
-- x: שאילתה פנימית, סופרת את ההתראות של כל מרשם בנפרד
-- n_open: כמה התראות עוד לא נסגרו, צריך לפחות אחת מתוכנית ראשית 1
-- n_resolved: כמה התראות נסגרו, צריך לפחות אחת מקובץ ההוכחה
-- bool_and: בודק אצל כל המרשמים שהדגל לרוקח דולק רק אם נשארה התראה פתוחה
INSERT INTO stage_d_check
SELECT 7, 'Trigger 2 opened an alert in Main 1 and resolved the one in the proof',
       sum(x.n_open) >= 1 AND sum(x.n_resolved) >= 1
       AND bool_and(pr.reviewrequired = (x.n_open > 0)),
       string_agg(x.alerts, ', ')
FROM (SELECT a.prescriptioncode,
             count(*) FILTER (WHERE a.status <> 'Resolved') AS n_open,
             count(*) FILTER (WHERE a.status = 'Resolved')  AS n_resolved,
             string_agg(a.alertid || ':' || a.status, ', ' ORDER BY a.alertid) AS alerts
      FROM labalert a
      WHERE a.prescriptioncode IS NOT NULL
      GROUP BY a.prescriptioncode) x
JOIN prescription pr ON pr.prescriptioncode = x.prescriptioncode;

-- 5. Procedure 2 and Function 2 agree, and requests exist for every batch that needs one.
-- בדיקה 8: הסטטוס ששמרה פרוצדורה 2 זהה למה שפונקציה 2 מחשבת
INSERT INTO stage_d_check
SELECT 8, 'batchstatus equals the forecast status for every batch',
       count(*) FILTER (WHERE w.batchstatus <> f.status) = 0,
       count(*) FILTER (WHERE w.batchstatus <> f.status) || ' mismatch(es) of ' || count(*)
FROM medwarehouse w CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid, DATE '2026-12-01', 60) f;

-- בדיקה 9: לכל אצווה שצריך להזמין יש בדיוק בקשה פתוחה אחת
INSERT INTO stage_d_check
SELECT 9, 'every Reorder/Critical batch has exactly one open request',
       bool_and(open_requests = 1), count(*) || ' batch(es)'
FROM (SELECT w.inventoryid, count(r.requestid) AS open_requests
      FROM medwarehouse w LEFT JOIN reorder_request r ON r.inventoryid = w.inventoryid AND r.status = 'Open'
      WHERE w.batchstatus IN ('Reorder', 'Critical')
      GROUP BY w.inventoryid) x;

-- 6. The expired-stock demonstration was rolled back.
-- בדיקה 10: ההדגמה של מלאי שפג תוקפו באמת בוטלה
INSERT INTO stage_d_check
SELECT 10, 'expired-stock demonstration left no write-off and no expired batch',
       (SELECT count(*) FROM stock_movement) = 0
       AND (SELECT count(*) FROM medwarehouse WHERE batchstatus = 'Expired') = 0,
       NULL;

-- 7. Every procedure run finished and was logged.
-- בדיקה 11: כל הרצה של פרוצדורה נרשמה ביומן עם שעת סיום
INSERT INTO stage_d_check
SELECT 11, 'every procedure run is logged with an end time',
       count(*) >= 3 AND bool_and(finishedat IS NOT NULL), count(*) || ' run(s)'
FROM program_run_log;

-- 8. The Stage C data and views are intact (27,647 results, plus one from Main 1 and one from the proof).
-- בדיקה 12: הנתונים והמבטים של שלב ג לא נפגעו
-- 27649: היו 27647 תוצאות, ועוד אחת מתוכנית ראשית 1 ואחת מקובץ ההוכחה
-- >=: כל הרצה נוספת של תוכנית ראשית 1 מוסיפה עוד תוצאה, ולכן מותר גם יותר
INSERT INTO stage_d_check
SELECT 12, 'Stage C row counts and views still work',
       (SELECT count(*) FROM patient) = 3500
       AND (SELECT count(*) FROM doctor) = 1000
       AND (SELECT count(*) FROM prescription) = 20000
       AND (SELECT count(*) FROM v_lab_results_overview) >= 27649
       AND (SELECT count(*) FROM v_pharmacy_prescriptions) = 20000
       AND (SELECT count(*) FROM v_medication_monitoring_compliance) > 0,
       'patient, doctor, prescription, three Stage C views';

-- מציג את תוצאות כל הבדיקות
SELECT checkno, ok, name, detail FROM stage_d_check ORDER BY checkno;

-- אם יש בדיקה שנכשלה זורק חריגה, ואם לא מדפיס שהכול עבר
DO $$
DECLARE v_failed integer; v_total integer;
BEGIN
    SELECT count(*) FILTER (WHERE NOT ok), count(*) INTO v_failed, v_total FROM stage_d_check;
    IF v_failed > 0 THEN
        RAISE EXCEPTION 'FAIL: % of % Stage D checks failed', v_failed, v_total;
    END IF;
    RAISE NOTICE 'PASS: % of % Stage D checks', v_total, v_total;
END $$;
