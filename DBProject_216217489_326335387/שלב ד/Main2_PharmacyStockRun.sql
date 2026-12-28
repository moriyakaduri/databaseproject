-- ====================================================================
-- [2] Main2_PharmacyStockRun.sql: תוכנית ראשית שנייה
-- ====================================================================
-- מה היא עושה
--   שלב 1: מזמנת את פונקציה 2 ומדפיסה את 5 האצוות שייגמרו ראשונות
--   שלב 2: מזמנת את פרוצדורה 2, שבודקת את כל המלאי
--   שלב 3: מדפיסה סיכום לפי סטטוס
--   שלב 4: מפעילה מרשם אחד שחיכה לתרופה שיש במלאי, וזה מפעיל את טריגר 1
-- איך מריצים
--   F5: פותחים את הקובץ בכלי השאילתות ומריצים את כולו
--   Messages: בלשונית הזו רואים את ההדפסות
--   Data Output: בלשונית הזו רואים את הטבלה שבסוף
-- שימו לב בהרצה חוזרת
--   בקשות הרכש כבר פתוחות, ולכן יופיעו 0 בקשות חדשות, וזה תקין
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4a]: סמנים מרומזים
--   [4c]: פקודה שמשנה נתונים
--   [4d]: הסתעפות
--   [4e]: לולאות
--   [4f]: חריגות
--   [4g]: רשומות
-- ====================================================================

-- Main program 2: the pharmacy's nightly stock run.
-- Calls Function 2 (fn_stock_forecast) and Procedure 2 (pr_pharmacy_stock_maintenance):
--   step 1  forecasts every batch with the function and prints the 5 with the fewest days of cover,
--   step 2  the procedure updates every batch and opens purchase requests,
--   step 3  prints the result of the run by batch status,
--   step 4  activates one waiting prescription whose medicine is in stock; this fires Trigger 1.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the purchase requests in Data Output.
-- DO: בלוק בלי שם שרץ פעם אחת ולא נשמר במסד
DO $$
DECLARE
    -- CONSTANT: התאריך, ומספר הימים קדימה לחישוב
    c_as_of   CONSTANT date    := DATE '2026-12-01';
    c_horizon CONSTANT integer := 60;
    -- [4g] record: רשומה שמחזיקה את האצווה הנוכחית
    v_batch    record;
    -- [4g] stock_forecast: רשומה שמקבלת את התוצאה של פונקציה 2
    v_forecast stock_forecast;
    v_status   record;
    v_rank     integer := 0;
    v_checked  integer;
    v_flagged  integer;
    v_reorders integer;
    v_written  integer;
    -- [4g] record: שתי רשומות לשלב 4. רשומה היא כרטיס אחד עם כמה פרטים
    -- v_rx: המרשם שבחרנו להפעיל
    v_rx       record;
    -- v_history: השורה שהטריגר כתב בהיסטוריה
    v_history  record;
BEGIN
    RAISE NOTICE '=== Main 2: pharmacy stock run as of %, horizon % days ===', c_as_of, c_horizon;

    -- Step 1: Function 2 for every batch, the 5 tightest batches are printed.
    -- [4a] FOR ... IN SELECT: סמן מרומז
    -- [4e] LOOP: לולאה על 5 האצוות עם הכי מעט ימי כיסוי
    -- LATERAL: מפעיל את פונקציה 2 על כל אצווה בטבלה
    FOR v_batch IN
        SELECT w.inventoryid
        FROM medwarehouse w
        CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid, c_as_of, c_horizon) f
        ORDER BY f.days_of_cover NULLS LAST, w.inventoryid
        LIMIT 5
    LOOP
        -- זימון הפונקציה: מפעיל את פונקציה 2 על אצווה אחת ושומר את הרשומה
        v_forecast := fn_stock_forecast(v_batch.inventoryid, c_as_of, c_horizon);
        v_rank := v_rank + 1;
        -- מדפיס את התחזית של האצווה
        RAISE NOTICE '%. batch % (%) | stock % / min % | % per day | % days of cover | in % days: % | % | order %',
            v_rank, v_forecast.inventoryid, v_forecast.medications, v_forecast.quantityinstock,
            v_forecast.minimumthreshold, v_forecast.avg_daily_use, v_forecast.days_of_cover,
            c_horizon, v_forecast.projected_stock, v_forecast.status, v_forecast.suggested_order_qty;
    END LOOP;

    -- Step 2: Procedure 2
    -- זימון הפרוצדורה: מפעיל את פרוצדורה 2 על כל המלאי
    -- ארבעת המשתנים האחרונים מקבלים ממנה את הסיכום
    CALL pr_pharmacy_stock_maintenance(c_as_of, c_horizon, v_checked, v_flagged, v_reorders, v_written);

    -- Step 3: the stock after the run
    -- [4a] FOR ... IN SELECT: סמן מרומז נוסף
    -- [4e] LOOP: לולאה שמדפיסה כמה אצוות וכמה יחידות יש בכל סטטוס
    FOR v_status IN
        SELECT batchstatus, count(*) AS batches, sum(quantityinstock) AS units
        FROM medwarehouse
        GROUP BY batchstatus
        ORDER BY batches DESC
    LOOP
        RAISE NOTICE '  %: % batch(es), % unit(s)', rpad(v_status.batchstatus, 12), v_status.batches, v_status.units;
    END LOOP;

    RAISE NOTICE 'Checked %, flagged %, new purchase requests %, units written off %',
        v_checked, v_flagged, v_reorders, v_written;

    -- ----------------------------------------------------------------
    -- שלב 4: גורמים לטריגר 1 לפעול
    -- הסיפור: מרשם אחד חיכה לתרופה. התרופה נמצאת במלאי, ולכן מפעילים אותו
    -- איך הטריגר מופעל: אף אחד לא קורא לו בשם
    --   אנחנו רק משנים את הסטטוס של המרשם, והוא מתעורר לבד
    -- ----------------------------------------------------------------
    -- Step 4: a waiting prescription becomes active -> Trigger 1

    -- חלק א: בוחרים מרשם אחד שמחכה
    -- [4a] SELECT ... INTO v_rx: סמן מרומז, מוצא מרשם אחד ושומר אותו ברשומה
    -- prescriptioncode: מספר המרשם
    -- medname: שם התרופה
    SELECT pr.prescriptioncode, m.medname
    INTO v_rx
    FROM prescription pr
    -- JOIN: מחבר את המרשם לתרופה שלו, ואת התרופה למקום שלה במחסן
    JOIN medication m   ON m.medicationcode = pr.medicationcode
    JOIN medwarehouse w ON w.inventoryid = m.inventoryid
    -- Pending: רק מרשמים שמחכים
    -- dateissued <= c_as_of: רק מרשמים שכבר נכתבו עד תאריך ההרצה
    -- Available: רק תרופות שהמלאי שלהן תקין
    WHERE pr.status = 'Pending' AND pr.dateissued <= c_as_of AND w.batchstatus = 'Available'
    -- ORDER BY ... DESC, LIMIT 1: לוקח רק אחד, את החדש ביותר
    ORDER BY pr.dateissued DESC, pr.prescriptioncode
    LIMIT 1;

    -- [4d] IF NOT FOUND: אם לא נמצא מרשם שמחכה, מדפיסים הודעה וזהו
    -- ELSE: אם נמצא מרשם, ממשיכים לחלקים הבאים
    IF NOT FOUND THEN
        RAISE NOTICE 'No waiting prescription was found, so Trigger 1 was not fired.';
    ELSE
        -- חלק ב: מפעילים את המרשם
        -- [4c] UPDATE: חשוב! זו הפקודה שמפעילה את טריגר 1
        -- status = Active: המרשם היה ממתין, ועכשיו הוא פעיל
        -- BEFORE UPDATE: כך הטריגר הוגדר, ולכן הוא פועל רגע לפני שהשינוי נשמר
        -- הטריגר בודק שהשינוי מותר, ורושם אותו בהיסטוריה
        UPDATE prescription
        SET status = 'Active'
        WHERE prescriptioncode = v_rx.prescriptioncode;

        -- חלק ג: מוכיחים שהטריגר פעל
        -- התוכנית לא כתבה כלום לטבלת ההיסטוריה, רק הטריגר כותב לשם
        -- [4a] SELECT ... INTO v_history: קורא את השורה האחרונה של המרשם ושומר אותה ברשומה
        -- oldstatus: הסטטוס הקודם
        -- newstatus: הסטטוס החדש
        SELECT h.oldstatus, h.newstatus
        INTO v_history
        FROM prescription_status_history h
        WHERE h.prescriptioncode = v_rx.prescriptioncode
        ORDER BY h.historyid DESC
        LIMIT 1;
        -- RAISE NOTICE: מדפיס את המרשם, את התרופה ואת השינוי
        RAISE NOTICE 'Trigger 1 fired: prescription % (%) changed from % to %, saved in the history table',
            v_rx.prescriptioncode, v_rx.medname, v_history.oldstatus, v_history.newstatus;
    END IF;
-- [4f] EXCEPTION WHEN OTHERS: תופס כל שגיאה שלא טופלה קודם
-- RAISE NOTICE: מדפיס את השגיאה
-- RAISE: זורק אותה הלאה
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 2 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the open purchase requests.
-- שאילתה רגילה מחוץ לבלוק, מציגה את בקשות הרכש הפתוחות
SELECT r.requestid, r.inventoryid, w.batchnumber, w.batchstatus, w.quantityinstock,
       w.minimumthreshold, r.requestedqty, r.reason, r.createdon, r.note
FROM reorder_request r
JOIN medwarehouse w ON w.inventoryid = r.inventoryid
WHERE r.status = 'Open'
ORDER BY r.reason, r.inventoryid;
