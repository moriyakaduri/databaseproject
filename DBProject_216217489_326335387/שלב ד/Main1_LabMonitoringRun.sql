-- ====================================================================
-- [2] Main1_LabMonitoringRun.sql: תוכנית ראשית ראשונה
-- ====================================================================
-- מה היא עושה
--   שלב 1: מזמנת את פונקציה 1 ומדפיסה את 10 הבדיקות המאחרות ביותר
--   שלב 2: מזמנת את פרוצדורה 1, שמזמינה את הבדיקות החסרות
--   שלב 3: מזמנת שוב את פונקציה 1 כדי לראות מה נשאר
--   שלב 4: המעבדה מבצעת בדיקה אחת והתוצאה חריגה, וזה מפעיל את טריגר 2
-- איך מריצים
--   F5: פותחים את הקובץ בכלי השאילתות ומריצים את כולו
--   Messages: בלשונית הזו רואים את ההדפסות
--   Data Output: בלשונית הזו רואים את הטבלה שבסוף
-- שימו לב בהרצה חוזרת
--   בדיקות שכבר הוזמנו לא יופיעו שוב, ולכן הרשימה תהיה קצרה
--   c_ward: כדי לראות רשימה מלאה משנים כאן למחלקה אחרת
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4a]: סמן מרומז
--   [4b]: קריאה מתוך הסמן שהפונקציה החזירה
--   [4c]: פקודות שמשנות נתונים
--   [4d]: הסתעפויות
--   [4e]: לולאות
--   [4f]: חריגות
--   [4g]: רשומות
-- ====================================================================

-- Main program 1: the lab's monitoring run for one ward (Cardiology).
-- Calls Function 1 (fn_monitoring_worklist) and Procedure 1 (pr_generate_monitoring_orders):
--   step 1  the function returns a REF CURSOR; the program reads it and prints the 10 most overdue tests,
--   step 2  the procedure opens lab orders for up to 150 prescriptions of the ward,
--   step 3  the function is called again to show how much of the worklist is left,
--   step 4  the lab performs one of the ordered tests; its abnormal result fires Trigger 2.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the new orders in Data Output.
-- DO: בלוק בלי שם שרץ פעם אחת ולא נשמר במסד
-- זו הדרך לכתוב תוכנית ראשית במסד הזה
DO $$
DECLARE
    -- CONSTANT: הערכים הקבועים של ההרצה
    -- התאריך, המחלקה, ומספר ההזמנות המקסימלי
    c_as_of      CONSTANT date    := DATE '2026-12-01';
    c_ward       CONSTANT varchar := 'Cardiology';
    c_max_orders CONSTANT integer := 150;
    -- [4b] refcursor: משתנה שיקבל את הסמן מפונקציה 1
    v_cursor  refcursor;
    -- [4g] record: רשומה שמחזיקה שורה אחת מהרשימה
    v_item    record;
    v_before  integer := 0;
    v_after   integer := 0;
    v_orders  integer;
    v_tests   integer;
    v_skipped integer;
    -- [4g] record: שתי רשומות לשלב 4. רשומה היא כרטיס אחד עם כמה פרטים
    -- v_test: הבדיקה שבחרנו לבצע
    v_test    record;
    -- v_alert: ההתראה שהטריגר פתח
    v_alert   record;
BEGIN
    RAISE NOTICE '=== Main 1: lab monitoring run for % as of % ===', c_ward, c_as_of;

    -- Step 1: Function 1 -> REF CURSOR
    -- זימון הפונקציה: מפעיל את פונקציה 1 ושומר את הסמן שהיא מחזירה
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_before');
    -- [4e] LOOP: לולאה שקוראת את הרשימה שורה אחר שורה
    LOOP
        -- [4b] FETCH: מושך את השורה הבאה מהסמן
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_before := v_before + 1;
        -- [4d] IF: מדפיס רק את 10 הראשונות, אבל סופר את כולן
        IF v_before <= 10 THEN
            RAISE NOTICE '%. prescription % | % | % -> % | due % | % days late | %',
                v_before, v_item.prescriptioncode, v_item.patient_name, v_item.ingredientname,
                v_item.testcode, v_item.due_date, v_item.days_overdue, v_item.suggested_priority;
        END IF;
    END LOOP;
    -- CLOSE: סוגרים את הסמן אחרי שסיימנו לקרוא
    CLOSE v_cursor;
    RAISE NOTICE 'Tests waiting to be ordered: %', v_before;

    -- Step 2: Procedure 1
    -- זימון הפרוצדורה: מפעיל את פרוצדורה 1
    -- שלושת המשתנים האחרונים מקבלים ממנה כמה נפתח, כמה תוזמן ועל כמה דילגנו
    CALL pr_generate_monitoring_orders(c_as_of, c_max_orders, c_ward, v_orders, v_tests, v_skipped);

    -- Step 3: Function 1 again
    -- זימון נוסף של פונקציה 1, הפעם רק כדי לספור מה נשאר
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_after');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_after := v_after + 1;
    END LOOP;
    CLOSE v_cursor;

    RAISE NOTICE 'Before: % | orders opened: % | tests scheduled: % | skipped: % | after: %',
        v_before, v_orders, v_tests, v_skipped, v_after;

    -- [4d] IF / ELSE: בדיקה עצמית
    -- הרשימה צריכה להתקצר בדיוק במספר הבדיקות שתוזמנו
    IF v_before - v_after <> v_tests THEN
        RAISE WARNING 'Expected the worklist to shrink by %, it shrank by %', v_tests, v_before - v_after;
    ELSE
        RAISE NOTICE 'Check passed: the worklist shrank by exactly the number of scheduled tests.';
    END IF;

    -- ----------------------------------------------------------------
    -- שלב 4: גורמים לטריגר 2 לפעול
    -- הסיפור: המעבדה מבצעת בדיקה אחת שהזמנו, והתוצאה יוצאת חריגה
    -- איך הטריגר מופעל: אף אחד לא קורא לו בשם
    --   אנחנו רק מכניסים תוצאה לטבלת התוצאות, והוא מתעורר לבד
    -- התוצאה היא הדגמה שלנו, היא לא הגיעה ממעבדה אמיתית
    -- ----------------------------------------------------------------
    -- Step 4: an abnormal result arrives -> Trigger 2

    -- חלק א: בוחרים בדיקה אחת שמחכה
    -- [4a] SELECT ... INTO v_test: סמן מרומז, מוצא בדיקה אחת ושומר אותה ברשומה
    -- labtestid: מספר הבדיקה
    -- testtypeid: סוג הבדיקה, למשל סוכר בדם
    -- prescriptioncode: המרשם שבגללו הבדיקה הוזמנה
    SELECT l.labtestid, l.testtypeid, o.prescriptioncode
    INTO v_test
    FROM labtest l
    -- JOIN: מחבר כל בדיקה להזמנה שלה, כדי לדעת לאיזה מרשם היא שייכת
    JOIN testorder o ON o.orderid = l.orderid
    -- AutoMonitoring: רק בדיקות שפרוצדורה 1 הזמינה
    -- Scheduled: רק בדיקות שנקבעו ועוד לא בוצעו
    WHERE o.ordersource = 'AutoMonitoring' AND l.status = 'Scheduled'
    -- ORDER BY ... DESC, LIMIT 1: לוקח רק אחת, את האחרונה שהוזמנה
    ORDER BY l.labtestid DESC
    LIMIT 1;

    -- [4d] IF NOT FOUND: אם לא נמצאה בדיקה שמחכה, מדפיסים הודעה וזהו
    -- ELSE: אם נמצאה בדיקה, ממשיכים לחלקים הבאים
    IF NOT FOUND THEN
        RAISE NOTICE 'No scheduled test is waiting, so Trigger 2 was not fired.';
    ELSE
        -- חלק ב: מסמנים שהבדיקה בוצעה
        -- [4c] UPDATE: משנה את הסטטוס של הבדיקה מנקבעה לבוצעה
        -- scheduledat, startedat, completedat: מתי נקבעה, מתי התחילה ומתי הסתיימה
        -- technicianid: הטכנאי שביצע, כאן פשוט לוקחים את הטכנאי הראשון
        UPDATE labtest
        SET status = 'Completed',
            scheduledat = c_as_of + time '12:00',
            startedat   = c_as_of + time '12:00',
            completedat = c_as_of + time '13:00',
            technicianid = (SELECT min(technicianid) FROM labtechnician)
        WHERE labtestid = v_test.labtestid;

        -- חלק ג: מכניסים תוצאה חריגה
        -- [4c] INSERT: חשוב! זו הפקודה שמפעילה את טריגר 2
        -- AFTER INSERT: כך הטריגר הוגדר, ולכן הוא פועל מיד אחרי שהתוצאה נוספה
        -- max: מוצא את הערך הכי גבוה שנמדד אי פעם בסוג הבדיקה הזה
        -- 1.25: מכפילים את הערך הזה, כדי שהתוצאה תהיה גבוהה ממנו ברבע ובטוח חריגה
        -- isabnormal = true: מסמנים שהתוצאה חריגה
        INSERT INTO testresult (numericvalue, resultedat, isabnormal, labtestid)
        SELECT 1.25 * max(r.numericvalue), c_as_of + time '14:00', true, v_test.labtestid
        FROM testresult r
        JOIN labtest l ON l.labtestid = r.labtestid
        WHERE l.testtypeid = v_test.testtypeid;

        -- חלק ד: מוכיחים שהטריגר פעל
        -- labalert: טבלת ההתראות. התוכנית לא כתבה בה כלום, רק הטריגר כותב בה
        -- [4a] SELECT ... INTO v_alert: קורא את ההתראה האחרונה של המרשם ושומר אותה ברשומה
        SELECT a.alertid, a.severity, a.status, a.message
        INTO v_alert
        FROM labalert a
        WHERE a.prescriptioncode = v_test.prescriptioncode
        ORDER BY a.alertid DESC
        LIMIT 1;
        -- RAISE NOTICE: מדפיס את מספר ההתראה, החומרה, הסטטוס וההודעה
        RAISE NOTICE 'Trigger 2 fired: alert % | % | % | %',
            v_alert.alertid, v_alert.severity, v_alert.status, v_alert.message;
    END IF;
-- [4f] EXCEPTION WHEN OTHERS: תופס כל שגיאה שלא טופלה קודם
-- RAISE NOTICE: מדפיס את השגיאה
-- RAISE: זורק אותה הלאה, כדי שלא תיעלם בשקט
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 1 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the automatic orders and their tests.
-- שאילתה רגילה מחוץ לבלוק, מציגה את ההזמנות האוטומטיות שנוצרו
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
