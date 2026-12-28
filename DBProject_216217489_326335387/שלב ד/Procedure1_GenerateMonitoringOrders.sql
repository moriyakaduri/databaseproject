-- ====================================================================
-- [2] Procedure1_GenerateMonitoringOrders.sql: פרוצדורה ראשונה
-- ====================================================================
-- מה היא עושה
--   עוברת על המרשמים שחסרות להם בדיקות
--   פותחת לכל מרשם הזמנה במעבדה, ומתזמנת בדיקה לכל סוג שחסר
-- איך מזמנים אותה
--   CALL: פרוצדורה מזמנים בפקודה הזו ולא בתוך שאילתה
-- מי מזמן אותה
--   Main1_LabMonitoringRun.sql: תוכנית ראשית 1
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4a]: סמן מפורש
--   [4c]: פקודות שמשנות נתונים
--   [4d]: הסתעפויות
--   [4e]: לולאות
--   [4f]: חריגות
--   [4g]: רשומה
-- ====================================================================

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
-- CREATE OR REPLACE PROCEDURE: יוצר את הפרוצדורה, או מחליף אותה אם היא קיימת
-- p_as_of: התאריך שלפיו בודקים
-- p_max_orders: כמה הזמנות לכל היותר לפתוח בהרצה אחת
-- p_ward_type: סוג המחלקה, ואם לא שולחים אותו עובדים על כל המחלקות
CREATE OR REPLACE PROCEDURE pr_generate_monitoring_orders(
    p_as_of          date    DEFAULT DATE '2026-12-01',
    p_max_orders     integer DEFAULT 150,
    p_ward_type      varchar DEFAULT NULL,
    -- INOUT: פרמטר שנכנס וגם חוזר, וכך הפרוצדורה מחזירה מספרים בסוף
    -- p_orders_created: כמה הזמנות נפתחו
    -- p_tests_created: כמה בדיקות תוזמנו
    -- p_skipped: על כמה מרשמים דילגנו בגלל שגיאה
    INOUT p_orders_created integer DEFAULT 0,
    INOUT p_tests_created  integer DEFAULT 0,
    INOUT p_skipped        integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    -- Explicit cursor: one row per prescription, with the missing test types as an array.
    -- [4a] CURSOR: סמן מפורש עם פרמטרים
    -- כל שורה שלו היא מרשם אחד עם כל הבדיקות שחסרות לו
    -- array_agg: אוסף את סוגי הבדיקות למערך אחד
    c_due CURSOR (c_as_of date, c_ward varchar) FOR
        SELECT d.prescriptioncode,
               d.patientid,
               d.doctorid,
               max(d.days_overdue)                              AS worst_overdue,
               array_agg(d.testtypeid ORDER BY d.testcode)      AS testtypes,
               string_agg(d.testcode, ', ' ORDER BY d.testcode) AS testcodes,
               min(d.ingredientname)                            AS ingredientname
        -- [4] קורא מפונקציית העזר, שמחברת בין בית המרקחת למעבדה
        FROM fn_monitoring_due(c_as_of, 7) d
        WHERE d.order_state = 'NotOrdered'
          AND (c_ward IS NULL OR d.wardtype = c_ward)
        GROUP BY d.prescriptioncode, d.patientid, d.doctorid
        -- המרשם עם האיחור הגדול ביותר יטופל ראשון
        ORDER BY worst_overdue DESC, d.prescriptioncode;

    -- [4g] record: רשומה שמחזיקה את המרשם הנוכחי
    v_rx         record;
    v_testtypeid integer;
    v_orderid    integer;
    v_priority   varchar(20);
    v_runid      integer;
    v_stale      integer;
    -- jsonb: מונה של כמה הזמנות נפתחו בכל עדיפות
    v_by_priority jsonb := '{"STAT": 0, "Urgent": 0, "Routine": 0}';
BEGIN
    -- [4d] IF: בדיקת פרמטרים
    -- [4f] RAISE EXCEPTION: חריגה אם פרמטר חסר או לא תקין
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL' USING ERRCODE = 'null_value_not_allowed';
    END IF;
    IF p_max_orders IS NULL OR p_max_orders <= 0 THEN
        RAISE EXCEPTION 'p_max_orders must be a positive number, got %', p_max_orders
            USING ERRCODE = 'invalid_parameter_value',
                  HINT = 'Example: CALL pr_generate_monitoring_orders(DATE ''2026-12-01'', 50, NULL, NULL, NULL, NULL);';
    END IF;

    -- איפוס המונים לפני שמתחילים
    p_orders_created := 0;
    p_tests_created  := 0;
    p_skipped        := 0;

    -- [4c] INSERT: פותח שורה ביומן ההרצות
    -- RETURNING ... INTO: מחזיר את המספר של השורה החדשה אל משתנה
    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_generate_monitoring_orders', p_as_of)
    RETURNING runid INTO v_runid;

    -- Housekeeping: automatic tests that waited more than 30 days and never started are cancelled.
    -- [4c] UPDATE: מבטל בדיקות אוטומטיות שחיכו יותר מ-30 יום ולא התחילו
    UPDATE labtest l
    SET status = 'Cancelled'
    FROM testorder o
    WHERE l.orderid = o.orderid
      AND o.ordersource = 'AutoMonitoring'
      AND l.status = 'Scheduled'
      AND l.scheduledat < p_as_of - 30;
    -- GET DIAGNOSTICS: בודק כמה שורות הפקודה האחרונה שינתה
    GET DIAGNOSTICS v_stale = ROW_COUNT;
    -- [4d] IF: מדפיס הודעה רק אם באמת בוטלו בדיקות
    IF v_stale > 0 THEN
        RAISE NOTICE 'Cancelled % stale automatic test(s)', v_stale;
    END IF;

    -- [4a] OPEN: פותחים את הסמן המפורש
    OPEN c_due(p_as_of, p_ward_type);
    -- [4e] LOOP: לולאה שרצה פעם אחת לכל מרשם
    LOOP
        -- [4a] FETCH: קורא את המרשם הבא אל הרשומה
        FETCH c_due INTO v_rx;
        -- [4e] EXIT WHEN: שני תנאי יציאה מהלולאה
        -- נגמרו המרשמים, או שהגענו למספר ההזמנות המותר
        EXIT WHEN NOT FOUND;
        EXIT WHEN p_orders_created >= p_max_orders;

        -- [4d] CASE: קובע עדיפות לפי ימי האיחור
        -- STAT: יותר מ-60 ימים
        -- Urgent: יש איחור
        -- Routine: המועד עוד לא עבר
        v_priority := CASE
                          WHEN v_rx.worst_overdue > 60 THEN 'STAT'
                          WHEN v_rx.worst_overdue > 0  THEN 'Urgent'
                          ELSE 'Routine'
                      END;

        -- [4f] BEGIN ... EXCEPTION: בלוק נפרד לכל מרשם
        -- אם מרשם אחד נכשל, רק הוא מתבטל וההרצה ממשיכה לבא אחריו
        BEGIN   -- one subtransaction per prescription
            -- [4c] INSERT: פותח הזמנת בדיקה חדשה שמקושרת למרשם
            INSERT INTO testorder (orderedat, priority, notes, patientid, doctorid, prescriptioncode, ordersource)
            VALUES (p_as_of + time '07:00',
                    v_priority,
                    format('Automatic monitoring of %s for prescription %s: %s (worst delay %s days)',
                           v_rx.ingredientname, v_rx.prescriptioncode, v_rx.testcodes, v_rx.worst_overdue),
                    v_rx.patientid,
                    v_rx.doctorid,
                    v_rx.prescriptioncode,
                    'AutoMonitoring')
            -- RETURNING ... INTO: שומר את מספר ההזמנה, כי הבדיקות צריכות אותו
            RETURNING orderid INTO v_orderid;

            -- [4e] FOREACH: לולאה פנימית שעוברת על מערך הבדיקות של המרשם
            FOREACH v_testtypeid IN ARRAY v_rx.testtypes LOOP
                -- [4c] INSERT: מתזמן בדיקה אחת למחר
                -- שעת הבדיקה נקבעת לפי העדיפות, הדחוף ביותר ראשון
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

            -- מעדכנים את המונה הכללי ואת המונה של העדיפות
            p_orders_created := p_orders_created + 1;
            v_by_priority := jsonb_set(v_by_priority, ARRAY[v_priority],
                                       to_jsonb((v_by_priority ->> v_priority)::integer + 1));
        -- [4f] EXCEPTION WHEN: תופס שלושה סוגי שגיאות של נתונים לא תקינים
        -- foreign_key_violation: הפניה לשורה שלא קיימת
        -- check_violation: ערך שלא עומד באילוץ
        -- not_null_violation: ערך חובה חסר
        EXCEPTION
            WHEN foreign_key_violation OR check_violation OR not_null_violation THEN
                -- סופרים את הדילוג ומדפיסים את הודעת השגיאה והקוד שלה
                p_skipped := p_skipped + 1;
                RAISE NOTICE 'Skipped prescription %: % (%)', v_rx.prescriptioncode, SQLERRM, SQLSTATE;
        END;
    END LOOP;
    -- [4a] CLOSE: סוגרים את הסמן המפורש
    CLOSE c_due;

    -- [4c] UPDATE: משלים ביומן את שעת הסיום ואת סיכום ההרצה
    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = p_orders_created + p_tests_created + v_stale,
        details      = format('ward=%s orders=%s tests=%s skipped=%s stale_cancelled=%s by_priority=%s',
                              coalesce(p_ward_type, 'all'), p_orders_created, p_tests_created,
                              p_skipped, v_stale, v_by_priority)
    WHERE runid = v_runid;

    -- הדפסת סיכום ללשונית ההודעות
    RAISE NOTICE 'pr_generate_monitoring_orders: % order(s), % test(s), % skipped, priorities %',
        p_orders_created, p_tests_created, p_skipped, v_by_priority;
END;
$$;

COMMENT ON PROCEDURE pr_generate_monitoring_orders(date, integer, varchar, integer, integer, integer) IS
    'Stage D Procedure 1: opens lab orders for monitoring tests that active prescriptions still need.';
