-- ====================================================================
-- [2] Function1_MonitoringWorklist.sql: פונקציה ראשונה
-- ====================================================================
-- פונקציה 1 (fn_monitoring_worklist)
-- מחזירה למעבדה רשימה של בדיקות שמטופלים צריכים ואף אחד עוד לא הזמין, מהמאחרת ביותר.
-- מה היא עושה
--   מחזירה למעבדה רשימת עבודה
--   אילו בדיקות חסרות למרשמים פעילים ועוד לא הוזמנו, מהמאחרת ביותר
-- מה היא מחזירה
--   REF CURSOR: מצביע לתוצאות, והקורא מושך ממנו כמה שורות שהוא רוצה
-- מי מזמן אותה
--   Main1_LabMonitoringRun.sql: תוכנית ראשית 1
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4a]: סמן מרומז
--   [4b]: החזרת סמן
--   [4d]: הסתעפויות
--   [4e]: לולאה
--   [4f]: חריגות
--   [4g]: רשומה
-- ====================================================================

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
-- CREATE OR REPLACE FUNCTION: יוצר את הפונקציה, או מחליף אותה אם היא קיימת
-- p_as_of: התאריך שלפיו בודקים
-- p_ward_type: סוג המחלקה, ואם לא שולחים אותו בודקים את כל המחלקות
-- p_horizon_days: כמה ימים קדימה להסתכל
-- p_cursor: השם שיינתן לסמן שחוזר
CREATE OR REPLACE FUNCTION fn_monitoring_worklist(
    p_as_of        date      DEFAULT DATE '2026-12-01',
    p_ward_type    varchar   DEFAULT NULL,
    p_horizon_days integer   DEFAULT 7,
    p_cursor       refcursor DEFAULT 'monitoring_worklist'
)
-- [4b] RETURNS refcursor: הפונקציה מחזירה סמן ולא טבלה
RETURNS refcursor
-- LANGUAGE plpgsql: השפה שמאפשרת משתנים, תנאים, לולאות וחריגות
LANGUAGE plpgsql
AS $$
-- DECLARE: כאן מגדירים את המשתנים של הפונקציה
DECLARE
    v_ward_exists boolean;
    v_valid_wards text;
    -- [4g] record: רשומה, משתנה אחד שמחזיק שורה שלמה עם כמה שדות
    v_bucket      record;
    v_to_order    integer := 0;
    v_ordered     integer := 0;
    v_sql         text;
-- BEGIN: מכאן מתחיל הקוד שרץ
BEGIN
    -- 1. Validate the parameters.
    -- [4d] IF / ELSIF: הסתעפות שבודקת אם הפרמטרים תקינים
    -- [4f] RAISE EXCEPTION: זורק חריגה, עוצר את הפונקציה ומחזיר הודעת שגיאה
    -- ERRCODE: קוד השגיאה, כדי שמי שקרא לפונקציה יוכל לזהות אותה
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL'
            USING ERRCODE = 'null_value_not_allowed';
    ELSIF p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 0 AND 90 THEN
        RAISE EXCEPTION 'p_horizon_days must be between 0 and 90, got %', p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    -- אם התקבלה מחלקה, בודקים שהיא באמת קיימת במסד
    IF p_ward_type IS NOT NULL THEN
        -- [4a] SELECT ... INTO: סמן מרומז
        -- המסד פותח וסוגר את הסמן לבד, והתוצאה נכנסת ישר למשתנה
        SELECT EXISTS (SELECT 1 FROM ward WHERE wardtype = p_ward_type)
        INTO v_ward_exists;                                   -- implicit cursor
        -- אם המחלקה לא קיימת, אוספים את כל השמות החוקיים כדי להציג אותם
        IF NOT v_ward_exists THEN
            SELECT string_agg(DISTINCT wardtype, ', ' ORDER BY wardtype)
            INTO v_valid_wards
            FROM ward;
            -- [4f] RAISE EXCEPTION: חריגה על מחלקה שלא קיימת
            -- HINT: רמז למשתמש, כאן רשימת המחלקות החוקיות
            RAISE EXCEPTION 'Unknown ward type "%"', p_ward_type
                USING ERRCODE = 'invalid_parameter_value',
                      HINT = 'Valid ward types: ' || v_valid_wards;
        END IF;
    END IF;

    -- 2. Summary for the person running it (implicit cursor in a FOR loop).
    -- [4a] FOR ... IN SELECT: סמן מרומז בתוך לולאה
    -- [4e] FOR ... LOOP: לולאה שעוברת על כל שורה בתוצאה
    -- [4g] v_bucket: בכל סיבוב הרשומה מקבלת את השורה הנוכחית
    FOR v_bucket IN
        SELECT CASE WHEN d.days_overdue > 0 THEN 'Overdue' ELSE 'Due within horizon' END AS bucket,
               d.order_state,
               count(*) AS tests
        -- קריאה לפונקציית העזר, שמחזירה את כל הבדיקות החסרות
        FROM fn_monitoring_due(p_as_of, p_horizon_days) d
        WHERE p_ward_type IS NULL OR d.wardtype = p_ward_type
        GROUP BY 1, 2
        ORDER BY 1, 2
    LOOP
        -- RAISE NOTICE: מדפיס הודעה ללשונית ההודעות, בלי לעצור
        RAISE NOTICE '  % / %: % test(s)', v_bucket.bucket, v_bucket.order_state, v_bucket.tests;
        -- [4d] CASE: הסתעפות, סופר בנפרד מה כבר הוזמן ומה עוד לא
        CASE v_bucket.order_state
            WHEN 'NotOrdered' THEN v_to_order := v_to_order + v_bucket.tests;
            ELSE v_ordered := v_ordered + v_bucket.tests;
        END CASE;
    END LOOP;

    -- הדפסת סיכום: כמה בדיקות צריך להזמין וכמה כבר הוזמנו
    RAISE NOTICE 'Monitoring worklist as of % (%): % test(s) to order, % already ordered',
        p_as_of, coalesce(p_ward_type, 'all wards'), v_to_order, v_ordered;

    -- 3. Build the query. The ward filter is added only when a ward was given.
    -- שאילתה דינמית: הטקסט של השאילתה נבנה בתוך משתנה ורץ רק אחר כך
    -- הסימנים של דולר עם מספר הם מקומות שמורים לערכים שיישלחו בהמשך
    -- העדיפות נקבעת לפי האיחור
    --   STAT: יותר מ-60 ימי איחור
    --   Urgent: יש איחור, עד 60 ימים
    --   Routine: המועד עוד לא עבר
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
    -- [4d] IF: מוסיף סינון לפי מחלקה רק אם התקבלה מחלקה
    -- הערך נשלח בנפרד ולא מודבק לטקסט, וכך נמנעת הזרקת קוד זדוני
    IF p_ward_type IS NOT NULL THEN
        v_sql := v_sql || ' AND d.wardtype = $3';
    END IF;
    v_sql := v_sql || ' ORDER BY d.days_overdue DESC, d.prescriptioncode, d.testcode';

    -- 4. Open the REF CURSOR and hand it to the caller.
    -- [4b] OPEN ... FOR EXECUTE: פותח את הסמן על השאילתה שנבנתה
    -- USING: שולח את הערכים למקומות השמורים לפי הסדר
    OPEN p_cursor FOR EXECUTE v_sql USING p_as_of, p_horizon_days, p_ward_type;
    -- [4b] RETURN: מחזיר את הסמן הפתוח למי שקרא לפונקציה
    RETURN p_cursor;
END;
$$;

COMMENT ON FUNCTION fn_monitoring_worklist(date, varchar, integer, refcursor) IS
    'Stage D Function 1: REF CURSOR with monitoring tests to order, most overdue first.';
