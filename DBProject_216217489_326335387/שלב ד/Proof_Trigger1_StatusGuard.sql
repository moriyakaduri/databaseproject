-- ====================================================================
-- Proof_Trigger1_StatusGuard.sql: הוכחה שטריגר 1 עובד
-- ====================================================================
-- מה הקובץ עושה
--   מבצע שינוי סטטוס חוקי ומראה מה הטריגר עשה
--   ואז מנסה שני שינויים לא חוקיים ומראה שהם נחסמו
-- ====================================================================

-- Proof for Trigger 1 (trg_prescription_status_guard). Run after Main1_LabMonitoringRun.sql.
-- Uses the first prescription that received an automatic monitoring order.

-- 1. Before: the prescription and its scheduled monitoring tests.
-- המצב לפני: סטטוס המרשם וכמה בדיקות מתוזמנות יש לו
SELECT pr.prescriptioncode, pr.status, pr.statuschangedat,
       count(l.labtestid) FILTER (WHERE l.status = 'Scheduled') AS scheduled_tests
FROM prescription pr
JOIN testorder o ON o.prescriptioncode = pr.prescriptioncode AND o.ordersource = 'AutoMonitoring'
JOIN labtest l   ON l.orderid = o.orderid
WHERE pr.prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')
GROUP BY pr.prescriptioncode;

-- 2. A legal change: Active -> Cancelled. The trigger writes history and cancels the scheduled tests.
-- UPDATE: שינוי חוקי, ממרשם פעיל למבוטל
-- הפקודה הזו היא שמפעילה את הטריגר, אף אחד לא קורא לו ישירות
UPDATE prescription
SET status = 'Cancelled'
WHERE prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

-- 3. After: status, change time, history row and the cancelled tests.
-- המצב אחרי: הסטטוס השתנה, נוספה היסטוריה והבדיקות בוטלו
SELECT pr.prescriptioncode, pr.status, pr.statuschangedat,
       h.oldstatus, h.newstatus, h.changedby, h.note,
       (SELECT count(*) FROM testorder o JOIN labtest l ON l.orderid = o.orderid
        WHERE o.prescriptioncode = pr.prescriptioncode AND l.status = 'Cancelled') AS cancelled_tests
FROM prescription pr
JOIN prescription_status_history h ON h.prescriptioncode = pr.prescriptioncode
WHERE pr.prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

-- 4. An illegal change: Cancelled -> Active. The trigger throws HS001.
--    The DO block catches the error only so that this file runs to the end;
--    to see the raw error in pgAdmin, run the UPDATE inside the block on its own.
-- שינוי לא חוקי: מנסים להחזיר מרשם מבוטל לפעיל
-- [4f] EXCEPTION: תופס את קוד השגיאה שהמצאנו ומדפיס אותו
DO $$
DECLARE
    v_code    integer;
    v_message text;
    v_hint    text;
    v_state   text;
BEGIN
    SELECT min(prescriptioncode) INTO v_code FROM testorder WHERE ordersource = 'AutoMonitoring';
    UPDATE prescription SET status = 'Active' WHERE prescriptioncode = v_code;
    RAISE NOTICE 'Unexpected: the illegal change was accepted';
EXCEPTION
    WHEN SQLSTATE 'HS001' THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_message = MESSAGE_TEXT, v_hint = PG_EXCEPTION_HINT;
        RAISE NOTICE 'Rejected as expected. SQLSTATE %: % | HINT: %', v_state, v_message, v_hint;
END;
$$;

-- 5. Also illegal: Completed is final.
-- עוד שינוי לא חוקי: מרשם שהושלם הוא סופי ואסור לשנות אותו
DO $$
DECLARE
    v_code    integer;
    v_message text;
    v_hint    text;
BEGIN
    SELECT min(prescriptioncode) INTO v_code FROM prescription WHERE status = 'Completed';
    UPDATE prescription SET status = 'Pending' WHERE prescriptioncode = v_code;
EXCEPTION
    WHEN SQLSTATE 'HS001' THEN
        GET STACKED DIAGNOSTICS v_message = MESSAGE_TEXT, v_hint = PG_EXCEPTION_HINT;
        RAISE NOTICE 'Rejected as expected: % | HINT: %', v_message, v_hint;
END;
$$;

-- The status did not change after the rejected updates.
-- מוודא שהסטטוס לא השתנה אחרי הניסיונות שנחסמו
SELECT prescriptioncode, status FROM prescription
WHERE prescriptioncode = (SELECT min(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');
