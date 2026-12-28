-- ====================================================================
-- [4f] Proof_Exceptions.sql: הוכחה שהחריגות עובדות
-- ====================================================================
-- מה הקובץ עושה
--   קורא לכל תוכנית עם ערך שגוי בכוונה
--   תופס את השגיאה ומדפיס אותה
-- אם הכול תקין, כל קריאה שגויה נדחית עם הודעה ברורה
-- ====================================================================

-- Proof of the exception handling in the functions and procedures.
-- Each DO block calls a program with a bad argument, catches the error and prints it.
-- To see a raw error in pgAdmin, run the call inside a block on its own.

-- Function 1: unknown ward -> invalid_parameter_value (22023) with a HINT listing the valid wards.
-- בדיקה 1: שם מחלקה עם שגיאת כתיב, פונקציה 1 צריכה לדחות אותו
-- PERFORM: מפעיל פונקציה בלי להשתמש בערך שהיא מחזירה
-- GET STACKED DIAGNOSTICS: קורא את פרטי השגיאה שנתפסה
DO $$
DECLARE v_message text; v_hint text; v_state text;
BEGIN
    PERFORM fn_monitoring_worklist(DATE '2026-12-01', 'Kardiology');
EXCEPTION WHEN invalid_parameter_value THEN
    GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_message = MESSAGE_TEXT, v_hint = PG_EXCEPTION_HINT;
    RAISE NOTICE 'Function 1 rejected the call. SQLSTATE %: % | HINT: %', v_state, v_message, v_hint;
END $$;

-- Function 2: batch that does not exist -> no_data_found (P0002), raised from inside a nested block.
-- בדיקה 2: אצווה שלא קיימת, פונקציה 2 צריכה לדחות אותה
DO $$
DECLARE v_message text; v_state text;
BEGIN
    PERFORM fn_stock_forecast(99999);
EXCEPTION WHEN no_data_found THEN
    GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_message = MESSAGE_TEXT;
    RAISE NOTICE 'Function 2 rejected the call. SQLSTATE %: %', v_state, v_message;
END $$;

-- Procedure 1: zero orders -> invalid_parameter_value.
-- בדיקה 3: מספר הזמנות 0, פרוצדורה 1 צריכה לדחות אותו
DO $$
DECLARE v_message text; v_hint text; v_orders integer; v_tests integer; v_skipped integer;
BEGIN
    CALL pr_generate_monitoring_orders(DATE '2026-12-01', 0, NULL, v_orders, v_tests, v_skipped);
EXCEPTION WHEN invalid_parameter_value THEN
    GET STACKED DIAGNOSTICS v_message = MESSAGE_TEXT, v_hint = PG_EXCEPTION_HINT;
    RAISE NOTICE 'Procedure 1 rejected the call: % | HINT: %', v_message, v_hint;
END $$;

-- Procedure 2, second run on the same date: every open purchase request already exists,
-- so each INSERT hits uq_reorder_request_open and the unique_violation handler updates it instead.
-- בדיקה 4: הרצה שנייה של פרוצדורה 2 על אותו תאריך
-- כל הבקשות כבר קיימות, ולכן צפויות 0 בקשות חדשות
DO $$
DECLARE v_checked integer; v_flagged integer; v_new integer; v_written integer;
BEGIN
    CALL pr_pharmacy_stock_maintenance(DATE '2026-12-01', 60, v_checked, v_flagged, v_new, v_written);
    RAISE NOTICE 'Second run: % new request(s) (expected 0, duplicates were caught)', v_new;
END $$;

-- מציג כמה בקשות פתוחות יש, וכמה מהן עודכנו בהרצה החוזרת
SELECT count(*) AS open_requests,
       count(*) FILTER (WHERE note LIKE '%rechecked%') AS rechecked_requests
FROM reorder_request WHERE status = 'Open';

-- The run log of all procedure runs.
-- מציג את יומן ההרצות של הפרוצדורות
SELECT runid, programname, asofdate, rowsaffected, details
FROM program_run_log ORDER BY runid;
